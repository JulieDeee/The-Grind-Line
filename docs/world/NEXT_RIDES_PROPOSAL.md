# The next rides: a faster bike, a row boat and a moped

Transportation & Logistics, 2026-12-24. **Decided since:** the Road Bike is B, the club
road bike, at 29 studs a second, $2,000 from Level 13 (Julie, 2026-12-24 and 25). Julie approved pictures of
the real model (2026-12-25): it goes on sale with Level 13's switch. The row boats are chosen too (section 2). The moped has a
level only, and can wait.

| Ride | Opens | Recommended | Top speed |
|---|---|---|---|
| Road Bike, the faster bike | Level 13, $2,000 (Julie, 2026-12-24) | **Chosen:** B, the club road bike (Julie, 2026-12-25) | 29 studs a second (Julie, 2026-12-25) |
| Row boat | Level 15 (Julie, 2026-12-24) | **Chosen:** A for the first 10 finished rows, then B (Julie, 2026-12-24) | 9 |
| Moped | Level 20 (Julie, 2026-12-24) | A, the classic step-through | 36 |

For comparison: walking is 16 to 21 with Fitness, the Cruiser Bicycle 26, Maplewood's traffic 26, the work pickup 50.

**Pictures:** three candidates of each, drawn to scale with a rider, are in `captures/ride-candidates/` (`bike.png`,
`boat.png`, `moped.png`). They are drawings that show shape, size and color, not the finished models. The page that
draws them is `tools/westbridge-plan/ride-candidates.html`. Once Julie picks one of each, she sees pictures of the
real model before it goes on sale.

## 1. The Road Bike

**Julie's choice (2026-12-25): "B, the club bike"**, and "lets do the speed at 29" (31 was proposed). That is about a
ninth faster than the Cruiser's 26. The speed is one number, `ROAD_BIKE_SPEED` in `Config/Vehicles`, and the item's own
line has to say the same.

**The model (2026-12-25, on disk):** drop bars, white fork and rear stays, silver rims, the shop's name on both
sides, a lamp and a reflector. It comes in the library's seven paints, blue first. The wheels and the cranks turn. The
basket stands on a small front rack that is only there when the basket is; the panniers go over the back wheel. About
9,000 triangles with the basket's rack. `tools/vehicle-assets/road-bike/make.ps1` makes it, and `VK.roadBike` puts it
together in Studio.

**The three candidates Julie saw:**

| | Candidate | For | Against |
|---|---|---|---|
| A | The black and orange bike in Spoke & Pedal's window | the model exists | one solid piece: no paint choice, and its wheels can't turn |
| **B** | **The club road bike** (chosen) | clearly an upgrade; the library's paints; suits the Cycling Club later | a new model |
| C | The fast town bike | the easiest fit for the basket | looks much like the Cruiser |

**Deliveries.** The basket and panniers move to it, with the same four packages. Its owner keeps every delivery job.
What has to change for that:

- `Config/Cargo`: the bike gets the same two slots, both accessories list it, and each gets its own mounting point,
  because the frame is a different shape;
- `Config/Items`: today the basket can only be bought by someone who owns the Cruiser. It should accept either bike;
- the words "Fits the Cruiser Bicycle" on both accessories.

**What it does to delivery pay:** no pay changes. The tip's target time is worked out at 26 studs a second, so tips
stay exactly as reachable for a Cruiser owner and become a little easier on the faster bike.

**Riding, parking and work areas** are the Cruiser's, unchanged: the same controls, the same Ride button, no jumping,
and the closed work areas stop it at the tape.

**The Cycling Club** opens at Level 21 in Cedarbrook. Run checkpoints refuse anyone faster than 24, so the club needs
its own checkpoint speed. That belongs to its own plan. The Cruiser should be welcome in the club too.

## 2. The row boat, on Westbridge's lake

**Speed: 9**, slower than walking, as rowing a wooden boat should be.

**Julie's choice (2026-12-24): "A until you hit 10 rows then B".** Both boats get built. A player's first 10 finished
rows are in A, the varnished lake boat; from the 11th on, they row B, the painted club boat. They are the same size
and the same speed, so B is a reward for the eye and never an advantage. C stays with Cedarbrook.

| | Candidate | For | Against |
|---|---|---|---|
| **A** | **The varnished lake boat** (rows 1 to 10) | steady and wide; matches the timber deck | dark wood on dark water |
| **B** | **The painted club boat** (row 11 on) | the same hull in white and green; easiest to see from the shore | looks like a club's boat, and the club is Cedarbrook's |
| C | The training boat | looks fast | best kept for Cedarbrook, which is for experienced rowers |

A and B are 12.5 long and 4.4 wide; with the oars out, about 10.5 across.

**The water allows a lap of about 250 studs.** That is the longest oval that keeps the boat's middle 9 from the
shore and the deck, worked out from the lake's own building sums. One lap takes about 28 seconds at 9, so three laps
(about 85 seconds) match a run club's length.

**Rows will vary: "anywhere from 1 to 2 min", on several courses** (Julie, 2026-12-24). At 9 that is about 540 to
1,080 studs of rowing, or two to four of these laps. Gameplay decides the courses and the rowing points
([ROWING_PLAN.md](../gameplay/ROWING_PLAN.md)). Every course has to keep the boat's middle 9 from the shore and the
deck; Transportation & Logistics checks each one against the lake.

**How it moves:**

- Push forward to row, sideways to turn, and let go to glide to a stop. The oars, the arms and the back move with
  each stroke. The rower faces backward, as in life; the camera looks the way the boat is going.
- The boat stays level at the water's surface, with a slight rock. It can't sink, tip over or leave the lake, and an
  invisible edge turns it gently along the shore.
- Boats pass through one another, as players do, so nobody can block the deck or a lap.
- The lake is a see-through surface with nothing solid in it, not Roblox's swimming water. So nobody gets out in the
  middle: getting out always puts the rower back on the deck.
- A button on the deck starts it. The deck has a railing on both sides and at the end, so the rower is placed in the
  boat just past the end of the deck. **Nothing on the deck or the shore has to move.** A gap in the railing would
  look more natural, but that is World's to offer and Julie's to choose.
- The boat belongs to the deck, not to the player: it appears for the row and goes away after.

This is a new kind of ride, so it needs the most testing of the three, first on Julie's phone.

**Where it stands (2026-12-29): in Studio's Edit, played and timed there, not saved yet, and switched off for players
(`Boats.OPEN`).** Testers have it at the top of the "Drive test" list. Nothing on the deck or the shore had to move.

| Course | Length of the line | Nearest the shore or deck | A steady rower, worked out | An ordinary thumb, worked out | An ordinary thumb, rowed in the game |
|---|---|---|---|---|---|
| Two Laps | 513 | 9.4 | 58 s | about 1:00 | 1:01 (in the club boat) |
| Buoy Weave | 698 | 12.5 | 1:19 | about 1:25 | 1:22 |
| Figure Eight | 891 | 9.4 | 1:41 | about 1:48 | 1:46 |
| Four Laps | 998 | 9.4 | 1:53 | about 1:56 | 1:58 |

No person has rowed them yet: `lune run tools/westbridge-plan/rowing-check` works them out with the game's own boat and an
unsteady robot thumb, and the last column is the same robot thumb rowing in a Studio play (2026-12-29). A careless one, who misses buoys and goes back, takes about 2:30 on Four Laps, and about 3:10 at worst.
Every course starts beside the deck's end and finishes at the first buoy past it.

- **The buoys:** nine, eight round the lap and one in the middle. They stand where World's plan has them (`LakeRowingPlan`, agreed
  2026-12-28), and `Boats.BUOYS` has the same numbers; World built them on 2026-12-29. The next buoy is lit, with an arrow over it, and must be passed on its
  own side (up to 13 studs out). Passing one on the wrong side isn't a fail: it stays lit until it's passed.
- **On a phone:** the left thumb rows and steers, wherever it lands on the left of the screen; the right thumb looks
  round; "Stop rowing" is at the top right. Keys: W, A, D, S, and F to stop. A controller: the left stick, and B.
- **The shore:** from 8.7 studs out it turns the boat along itself, and the boat's middle never comes nearer than 7.2.
- **The server's check:** ten times a second. A boat that goes faster than it can, jumps, or is on land is put back
  where it last was, and a buoy passed that way doesn't count.
- **The models:** `tools/vehicle-assets/row-boat` makes them (one hull and one oar, a picture for each boat). Julie approved both
  looks, then their upload ("Yes, upload them", 2026-12-28). All five files are on Roblox and passed its moderation: the
  meshes 131203601836219, the lake boat's picture 77039437160253, the club boat's 93648701910395, the shine
  92952361363089 and the metal 83620824227112. `VK.rowBoat` builds the boats from them, and
  both are in `ServerStorage.GrindLineAssets` (`RowBoatLake`, `RowBoatClub`).
- **The rower:** palms over the handles, leaning from the hips with each stroke. Each screen measures the rower's own arms
  and swings the oars only as far as they reach (`BoatDrive.sweep`), so small and tall bodies both keep hold.
- **For Gameplay:** `BoatService.begin(player, "Lake" or "Club", course)` and its events `Passed`, `Finished` and `Out`.
  Pay, XP, points, taking turns, the hourly limit and which boat are Gameplay's.

## 3. The moped

**Speed: 36.** Faster than any bike, and well under the pickup's 50.

| | Candidate | For | Against |
|---|---|---|---|
| **A** | **The classic step-through** (recommended) | reads as a moped at once; its rack can take a delivery box later | the most parts to model |
| B | The modern city moped | simple shapes | the closest in outline to a scooter |
| C | The delivery moped | made for deliveries | no moped deliveries are planned yet |

**Keeping it apart from the referral scooter:** the moped has a seat, big wheels, an engine sound, a lamp and a full
helmet, and it is bought with game money. The scooter's own plan stays closed until January 9; nothing here touches it.

- **How it rides:** the bike's way (the same thumbstick, Ride button and parking), not the pickup's pedals and
  steering slider. That is already proven on Julie's phone. The one doubt is that a bike turns on the spot, which may
  look wrong at 36. We test that first, and if it does, it moves to the pickup's driving system with its own handling.
- **Where it may ride:** roads, driveways and parking lots. On sidewalks, lawns and park paths it slows to walking
  pace instead of stopping, so nobody gets stuck. This slowing doesn't exist yet and is new work.
- **Parking:** the bike's rules (level ground, off the road, clear of doors and work areas). It is 6.1 long, so it
  fits wherever a bike does, and a car space too. No new parking is needed.
- **Traffic:** Maplewood's cars already stop for a player in the road and are never solid, so there are no crashes and
  no damage. At 36 a moped comes up behind a car doing 26 and passes through it, so it should ease off behind one.
  The cars' braking distance for a player at 36 needs checking.
- **Work areas:** the invisible edge that stops bikes and vehicles stops a moped too, with the same message.
- **A course first?** Yes: one short, free course at the Academy, about three minutes, taken once (start, stop, turn,
  give way, park). It fits the driving half of each hour, :00 to :40, between 0700 and 1500. If the Academy's courses
  aren't open by Level 20, the moped goes on sale without it, so the course never holds it up.

## 4. Are the speeds a problem?

**No, on paper. None is tested yet.**

- **Loading the map:** the game keeps 3,000 studs around each player loaded, which is almost the whole map, so nothing
  has to load faster for a faster ride. The pickup already drives at 50.
- **The movement checks:** each ride's limit follows its own speed by a fixed margin (29 becomes 33, 36 becomes 40).
  Nothing else is loosened, except that the shortest time the server accepts for a delivery leg is worked out from the
  fastest bicycle, so it drops by about a seventh for everyone. That is a small change and safe.
- **The boat** needs its own check, because no existing one covers something moving on water.

Before each goes on sale: a ride across both districts on Julie's phone, a slow connection, and a second player watching.

## 5. Order of work

1. The faster bike, for Level 13. It reuses almost everything the Cruiser has.
2. The two row boats, for Level 15, after Level 13's work, with Gameplay's courses and rowing points.
3. The moped, for Level 20. The compact car follows it; its level isn't set.

## 6. What Julie decides

**The Road Bike:** its look, its speed and the pictures of the real model are approved. Still to come: how a player
picks one of the seven paints (until then it's Blue).

**Later:** which moped (A, B or C), and whether it needs the short course first.

**Decided:** the row boats, A until 10 finished rows and then B (2026-12-24).
