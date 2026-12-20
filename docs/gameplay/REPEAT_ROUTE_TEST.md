# Repeat-route test: normal loading or steady memory growth? (Q-T11)

Prepared by Quality Assurance, 2026-12-19, for roadmap section 13, Q-T11. **Run 1 (Studio) is done:
normal loading** (see "Results" at the end). Runs 2–4 aren't run yet.

**Why:** on your phone, memory read about 1,035 to 1,475 MB and ping 31 to 35 ms. One reading can't
say whether that's the game loading what's around you, or memory that keeps growing the longer you
play. Riding the same route several times and reading the same places each lap tells them apart:
- **normal loading** levels off after the first lap;
- **a leak** rises every lap.

**Who runs it, and when:**

| Run | Who | Where | When |
|---|---|---|---|
| 1 | Executive Development | Studio, a playtest (one player, then stopped) | ✅ Done 2026-12-19, before saving version 91 |
| 2 | Julie | Your phone, Grind Line Test version 87 (published 2026-12-19) | When you test the publication, in its own sitting, and **before the first version-6 build is published** (it has no date: it waits for Gameplay's verification and your approval). After that, version 87 refuses your save |
| 3 | Executive Development | Studio | When building stops for the content freeze |
| 4 | Julie | Your phone, the newest Grind Line Test build | When building stops for the content freeze |

Studio's figures include the editor and the server, so a Studio run is compared only with another
Studio run, and a phone run only with another phone run.

## Where to read the numbers on the phone

Checked against Roblox's documentation on 2026-12-19.

**1. The Performance Stats bar (used for every reading).** Turn it on once:
1. Tap the Roblox menu (the Roblox logo at the top left).
2. Open Settings and turn on **Performance Stats**.

A bar at the top of the screen then shows:
- memory (**Mem**);
- **CPU** and **GPU**: milliseconds a frame, as in your December 17 readings;
- the network figures and **Ping**.

It may show no FPS figure. Work it out as **1000 ÷ the larger of CPU and GPU**. For example, CPU 20
ms and GPU 16 ms is 1000 ÷ 20 = 50 FPS. Tapping a figure opens its graph, where orange or red bars
are slow frames.

**2. The Developer Console (for the memory breakdown on lap 0 and the last lap).** Type `/console`
in chat, or go to the Roblox menu → Settings → Developer Console → Open.
- The bar at its top shows the client's memory and the average ping.
- The **Memory** tab breaks memory into categories, such as textures, meshes, Luau heap and
  instances.
- It doesn't show frame time or FPS, which is why the frame times come from Performance Stats.
  There's no "Stats" tab for your own device: "Server Stats" is the server's.
- Close the console before riding on.

**3. The drive test readout**, while you drive the pickup. It shows only while you're seated, in the
strip under the driving controls. Its **frame** figure is the frame time
(16.7 ms is 60 FPS, 33 ms is 30 FPS).

## Before you start

1. **Fully close Roblox, then join a new server.** The test starts from a fresh join, so don't run
   it in the middle of another session. If you also do the version 87 script, do this before it or
   after it, rejoining in between.
2. **Same conditions every lap:**
   - Do Not Disturb on, other apps closed, battery saver off, not charging;
   - the same Wi-Fi or mobile data the whole way (write which).
   - Note the phone model and the battery level.
3. **Go Off duty** in the Grind Line app, so no call or job changes the route. Then keep the
   in-game phone down for the whole test. Opening apps (Wallpapers especially) loads pictures,
   which would hide what you're looking for.
4. **You need:** the bike, and the **Drive test** button at the top right (your account is on the
   testers' list).
5. **Don't use Test sites** in the drive test panel, and don't take shortcuts. Every lap is ridden
   and driven the same way, because what loads depends on where you go.
6. **Lap 0:** stand at the start point (below) for 60 seconds after joining, then take reading A0.
   Also screenshot the Developer Console's Memory tab, scrolling it so every category shows.

## The route (one lap, about 5 to 6 minutes with the readings)

**Start and finish, point A:** on the sidewalk outside Maplewood Apartments' front door, facing
the street. Stand in the same spot and face the same way every time.

1. **Ride to Westbridge (about 1 minute).** Tap 🚲 and Ride. Go along Main Street past the shops,
   then up Maple Ave over the town line onto Westbridge Boulevard, as far as Gateway Drive.
2. **Commerce Park (about 1 minute).** Turn onto Gateway Drive toward Commerce Park. Turn onto
   the Service Road and ride past the docks to Commerce Way.
3. **To Motor Row (about 1 minute).** Turn onto Commerce Way toward Motor Row, across the
   Boulevard and past Auto Service and Collision & Recovery, to the Loop (east). Turn onto the Loop
   toward Gateway Drive, and into the Travel Center's truck parking.
4. **Point B, the truck parking.** Stop where the rigs park. Stay on the bike and stand still for
   10 seconds, then take reading B.
5. **Off the bike, into the pickup (about 1½ minutes).**
   1. Get off the bike. The truck parking is all asphalt, so the bike goes back to the Garage and
      the game says "No room to park here: it's back in the Garage". That's correct (Executive
      Development's Studio run found it).
   2. Tap Drive test → Spawn beside you: Work Pickup, then walk to the driver's door and tap
      Drive.
   3. Drive out onto the Loop (east) toward Gateway Drive. Turn round where it's safe, and drive
      back to the truck parking. Note the readout's **frame** figure on the straight.
   4. Park near your bike and tap Get out.
   5. **Look for your bike:** it's in the Garage, not left standing in the truck parking. Nothing
      of it should float or follow the pickup (Q-T6).
   6. Tap Drive test → Remove.
6. **Back on the bike and home (about 1½ minutes).** Tap 🚲 and Ride, to bring it out of the
   Garage and ride it. Ride the Loop to Gateway
   Drive and Gateway Drive back to the Boulevard. Cross the town line, go down Maple Ave and Main
   Street, and return to point A.
7. **Point A.** Get off the bike and stand still in the same spot for 10 seconds. Take reading A
   for this lap, and note the clock time.

Ride **4 laps**, or **5** if you have time. After the last lap's reading, screenshot the Developer
Console's Memory tab again, as on lap 0.

## The sheets

**Run:** ______ **Date:** ______ **Version:** ______ **Device:** ______ **Wi-Fi or data:** ______

**Point A (start and finish, the same spot each lap):**

| Lap | Clock time | Mem (MB) | CPU (ms) | GPU (ms) | FPS | Ping (ms) | Slow frames? |
|---|---|---|---|---|---|---|---|
| 0 (after joining) | | | | | | | |
| 1 | | | | | | | |
| 2 | | | | | | | |
| 3 | | | | | | | |
| 4 | | | | | | | |
| 5 | | | | | | | |

**Point B (the Travel Center's truck parking, on the bike):**

| Lap | Mem (MB) | CPU (ms) | GPU (ms) | FPS | Ping (ms) | Slow frames? |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |
| 4 | | | | | | |
| 5 | | | | | | |

**Each lap:**

| Lap | Pickup readout: frame (ms) | Readout: corrections, stops | Bike on the ground while you drove? | Pickup gone after Remove? | Phone warm? | Notes |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |
| 4 | | | | | | |
| 5 | | | | | | |

## How to read the results

Compare **point A lap by lap**: it's the same place, the same view and the same state each time.
Point B is the check on it.

**Normal loading:**
- Lap 1 reads higher than lap 0, because Westbridge, Motor Row and the pickup were loaded for the
  first time.
- From lap 2 on, the readings **level off**. They move a little up and a little down, by tens of MB
  either way, with no steady direction. Memory may fall, because streaming lets go of what you
  leave behind.

**A leak, or something kept that should have been let go:**
- Point A **rises every lap from lap 2 on**, even by a small amount, and point B does the same.
  It's the direction that counts, not the size.
- A rise of about the same size each lap points to something added once a lap and never removed.
  On this route that would be the bike's or the pickup's parts, which are what each lap adds and
  then removes.

**Frame time:**
- CPU and GPU at the same point should also level off.
- If they climb lap after lap and the phone is getting warm, that is likely the phone slowing down
  to cool, not the game.
- If they climb while the phone stays cool, especially with memory climbing too, something is
  piling up.

**Ping** should stay about where it was (31 to 35 ms in your earlier readings). Ping rising with
memory points at the network side.

**Your earlier 1,035 to 1,475 MB:** if point A sits near the bottom of that range and point B near
the top, the difference is where you were, not time played.

**Memory screenshots:** comparing the lap 0 and last-lap Memory tabs shows which category grew,
such as textures, meshes or the Luau heap. That's where the investigation starts.

## Afterwards

- **Send** the three sheets and the two Memory screenshots back through Executive Development.
- **QA** compares the laps and reports which pattern it is, with the category that grew if any.
- **Executive Development** records the figures in WESTBRIDGE_PERFORMANCE_GUIDE.md.
- **If it's a leak,** each department checks its own area: Transportation & Logistics the bicycle
  and the pickup, World the collision and the vegetation.
- **Findings come first.** Cutting visuals, trees, shadows or graphics quality needs your approval,
  and the tree-line shadows stay on.

**For the Studio runs (Executive Development):** use the same route, points and fields, read from
the client side of the playtest. Studio's frame times on this PC are low and only compare Studio
runs with each other. Stop the playtest afterwards.

## Results

### Run 1, Studio (Executive Development, 2026-12-19, before saving version 91)

The figures are in [WESTBRIDGE_PERFORMANCE_GUIDE.md](../world/WESTBRIDGE_PERFORMANCE_GUIDE.md),
"Repeat-route test, Studio run 1". QA compared the laps by this plan's rules.

**QA's reading: normal loading.** Nothing rises every lap at both points.
- **The server's count at point A was 77,037 after laps 2, 3 and 4:** identical. That's the
  strongest sign, because it's the whole world, with nothing streaming in or out.
- **The pickup:** each spawn added 96 instances, and Remove took all 96 away, every lap.
- **Point A, laps 2–4:**
  - the Lua heap went 1,029, 1,112, 1,036 MB: up and down, no direction;
  - parts stayed at 401, and textures went 247, 237, 237;
  - the client's instances went 82,730, 79,634, 81,824: streaming, no direction.
- **Lap 0 to lap 4, by category:** within a few MB each (the Lua heap +2, textures +3, mesh parts
  +2, GUI −5). The total change is about +5 MB over four laps.
- **Lap 1 against lap 0** rose only a little (the Lua heap +38, textures +5). In Studio much of
  the place is already near the start point, so the first lap adds less than on a phone.

**Two small things to watch in run 3, not leaks by this plan's rule:**
1. **Mesh parts at point A went 47, 48, 49 on laps 2, 3 and 4:** +1 MB a lap. Point B stayed at
   47, so it doesn't meet the rule ("point B does the same"). The figure is in whole MB, so one MB
   is the smallest step it can show. Run 3 reads mesh parts at both points again.
2. **The Lua heap at point B went 1,021, 1,057, 1,086 MB on laps 1, 3 and 4** (lap 2's reading was
   lost). Point A's heap came back to its lap 0 level (1,036 against 1,034), and the heap swung
   between 1,003 and 1,112 MB along the way. So it reads as garbage collection timing, not
   something kept. With lap 2 lost, B has only three readings.

**What run 1 didn't exercise** (from its own list of differences):
- **The pickup wasn't driven.** It was spawned and removed. Getting in builds the driving
  controls' parts on the player's screen, and getting out removes them. That per-lap work wasn't
  tested. Runs 2–4 drive it every lap.
- **The ride was scripted**, moving the character along the same roads. A real ride, and real
  riding physics, come in the phone runs.
- **Frame times, ping and Studio's total memory** say nothing here: Studio ran behind other
  windows, and the total includes the editor and is trimmed by Windows.

**For run 3 (Studio, at the content freeze):**
- drive the pickup each lap;
- take point B's reading every lap;
- read mesh parts and the client's instances at A and B, standing still 10 seconds first.
- The route is corrected above: at the truck parking the bike goes back to the Garage, by design.
