# Integrated mobile playtest: Grind Line Test, version 87

Prepared by Quality Assurance, 2026-12-18; moved to version 87 on 2026-12-19. **Not run yet.** This
is your script for the first full phone session on the private Grind Line Test publication of
Studio version 87. It takes about 65 minutes, or 70 with the steps marked "if there's time" or
"optional", which can go. You do it alone on one phone. (The file keeps its version 86 name, so
links to it still work.)

**What's new since your last full phone session** (version 70; the full lists are in Executive
Development's publication records):
- **In version 86:**
  - **Motor Row, all seven businesses:** Auto Service, the Precision Auto Spa, Economy Motors and
    Premier Automotive are new, and every site's vehicles have their colours. The red planning
    film is hidden, and Premier's PREMIER lettering is now SemiBold.
  - **Fashion:** the F07.3 clothing repairs ("Wear it now", the hair choice, the cap fit),
    preloading that scales with the catalog, and the ten lighter Threads meshes.
  - **Department 12:** 71 wallpapers (22 free, 22 cash, 27 Robux), the Robux icon in prices
    instead of "R$", and the floating street labels set aside.
  - **Transportation & Logistics:** the paint masks and the tow cab without its roof fairing.
- **In version 87 (published 2026-12-19):**
  - **The Part R fix** (87ef918): the whole outfit goes on again, and the Wardrobe says Wearing
    only for what's on your character. Section 8 is its retest.
  - **The floating bicycle (Q-T6):** the bike parks only on the ground near you, never on a
    vehicle, and can't be ridden or fetched while you're seated (V1, V5 and V6).
  - **Town Hall (Q-T5):** its lights, hung signs and ramp landing (T7).
  - **Star Laundry (Q-T4):** its doors opened, and less furniture in the way (C2).
  - **Maple Creek Trail (Q-T1):** its trees moved back from the path, none removed (T6).
  - **The planning labels (Q-T10)** over Westbridge's unbuilt sites are hidden in play (T5).
  - **The Enterprise Center**, built and waiting for your review (T8).
  - Westbridge's district list for Maps (D1), and Sedan A and SUV B in the vehicle library: neither
    shows on the phone yet.
  - **No new save format:** your save stays on version 5.

**What this session is for:** finding the phone's limits before more is built (roadmap section 13,
risk 5). No Motor Row building has ever been read on a phone, and the Commerce Park buildings have
only been ridden past.

**Also on this publication: the repeat-route test** ([REPEAT_ROUTE_TEST.md](REPEAT_ROUTE_TEST.md),
roadmap Q-T11). You ride the same route 4 or 5 times to tell normal loading from memory that keeps
growing. It takes about 25 to 30 minutes, in its own sitting from a fresh join. Do it before or
after this script, never in the middle.

## If you run short of time, don't skip these

These are the checks QA expects are most likely to fail:
1. **M7, Premier's showroom, and the readings at M1 and M6.** Studio's heaviest Motor Row views
   are Auto Service from Commerce Way (4.9 million triangles), Premier's showroom (3.7 million,
   most of it the town seen through the glass) and Economy Motors from Gateway Drive (710 draw
   calls, the most in Westbridge). Motor Row has never been read on a phone.
2. **T4, the bicycle turning hard left on its own** (checklist Q-B2). The cause is still unknown,
   and the diagnostic is still in the game.
3. **P1 and P2, the phone's rotation with the rotation lock on and off** (checklist 5.8). Studio
   can't show it, and the "Rotate to portrait" default depends on it.
4. **W7, buying a Robux wallpaper.** The 12 newest products, like the first 15, belong to the live
   game's universe, not Grind Line Test's. Roblox will probably refuse the purchase in the test
   copy. The icon checks (W4, W5) are the ones that count here.
5. **R2 and R6, clothing on a slow connection.** The see-through torso from F07.2 couldn't be
   forced in Studio. A phone on mobile data is where it would show.
   - **Update, 2026-12-19:** clothing failed on your phone in version 86, for a cause Fashion
     found. The fix is in version 87, and section 8 is its retest, with R12 added.

## Before you start (5 minutes, not counted)

1. **Version 87 is published** to Grind Line Test (you did it on 2026-12-19). Never publish the
   live game.
   - **Before the save format changes:** do this session, and the repeat-route test on version
     87, before the first build with the level cap (data version 6) is published to Grind Line
     Test. That publication has no date: it waits for Gameplay's verification and your approval.
   - Your first join on that build moves your save to version 6, and version 87 then refuses it.
     Nothing is lost, but version 87 can't be tested on your phone after that.
2. **Join a new server.** Servers that were already running keep the old version, and the
   driving testers' list is only read when a server starts. You can tell you're on version 87
   when there are no floating planning labels over Westbridge's unbuilt sites (T5).
3. **Prepare the phone:**
   - Turn on Do Not Disturb, because a real phone call slows Roblox down by itself.
   - Close other apps and turn off battery saver.
   - Don't test while charging or when the phone is hot.
4. **Write down at the top of your notes:** the phone model, iPhone or Android, Wi-Fi or mobile
   data, and the battery level.
5. **Turn on Performance Stats:** the Roblox menu → Settings → Performance Stats. The bar at the
   top shows Mem, CPU, GPU and Ping.
   - **FPS:** if the bar has no FPS figure, work it out as 1000 ÷ the larger of CPU and GPU. For
     example, CPU 25 ms gives 40 FPS.
   - For a memory cross-check, open the Developer Console and its Memory tab. Type `/console` in
     chat, or go to the Roblox menu → Settings → Developer Console → Open. The console shows memory
     and ping, but not frame times: those come from the Performance Stats bar.
6. **Have ready:**
   - a stopwatch on another device or a watch;
   - the phone's screenshot button, for anything odd;
   - **owned:** the bike with a basket, the Canvas Backpack and the Hi-Vis Work Vest;
   - **not owned:** one Threads top, for R1;
   - some spare cash.
7. **Don't change the graphics settings** to get better numbers. Note what you see.

**How to fill in the tables:**
- **Pass or Fail:** P, F, or "–" if you couldn't try it.
- **Notes:** anything odd, and what you were doing at the time.
- **Device:** write it only if you switch phones. Otherwise the model at the top counts.
- The numbers in brackets, such as (5.8), are the master testing checklist's rows. QA copies your
  results there.

## 1. Joining and loading (about 5 minutes)

1. **J-L1. Cold join.** Close the Roblox app fully. Start the stopwatch as you tap Play, and note
   the time at each of these:
   - you can walk (the thumbstick moves you);
   - your furniture is in your studio;
   - your outfit is on;
   - the first job call rings (stay on duty).

   Write the four times in the loading sheet (section 11).
   - **Good:**
     - Once you can move, nothing freezes.
     - Your furniture is there when you arrive, not 15 to 30 seconds later (O19).
     - The outfit goes on once, never half-dressed.
     - A call comes soon after you can move. In Studio it came 11 seconds after spawning.

     There's no phone loading time on record yet, so these times become the first.
2. **J-L2. The first reading.** Stand still in your studio for 10 seconds, then fill in reading
   1 in the readings sheet (section 11).
3. **J-L3. Textures.** Look at your furniture and clothing (5.7).
   - **Good:** every texture appears within a few seconds. Nothing stays grey or blank.
4. **J-L4. The log checks** (master checklist L1, L2 and L3). Open the Developer Console
   (`/console` in chat) and its Log. Look at the Server log, then the Client log, using the search
   box for `50 character`, then `Removed invalid attribute`, then `1024 bytes`.
   - **L3:** "Attribute total payload exceeds 1024 bytes" is a finding wherever it appears:
     screenshot it. Your real save is the fullest one there is, so this check matters most on your
     phone. On version 87 it's expected when you get into the pickup (the driving regression, fixed
     in Studio).
   - **Good on version 87:**
     - **L1:** no "exceeds 50 character limit" at all. Any line is a finding: screenshot it.
     - **L2:** "Removed invalid attribute" lines are expected for these names only, which their
       owners shorten at their next turns: Motor Row's CM…, TC… and FloodPole pieces, the
       academy's cones and trucks, the dogs, and MaterialService's GL_SW… and GL_TradeMulch.
       Any other name is a finding: screenshot it, because each line names its attribute.
   - The "Removed invalid attribute" lines come when the server starts. If the Server log doesn't go
     back that far, write "log too short": the Studio playtest checks it for sure.

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| J-L1 | Cold join: move, furniture, outfit, first call (O19) | | | |
| J-L2 | Reading 1 taken | | | |
| J-L3 | Furniture and clothing textures appear (5.7) | | | |
| J-L4 | Logs: no "exceeds 50 character limit"; "Removed invalid attribute" only for the known names (L1, L2) | | | |

## 2. The phone and its apps (about 7 minutes)

1. **P1. Rotation lock off** (your phone's own setting). Hold the phone sideways and tap the green
   phone button (5.8).
   - **Good:** the game turns upright and the in-game phone fills the screen. Closing it with ✕
     turns the game sideways again. The turn is quick, with no flicker or jump.
2. **P2. Rotation lock on.** Open the phone again (5.8).
   - **Good:** it stays sideways, and nothing turns by itself. Tapping 🔍 Bigger phone gives a big
     sideways phone that you can read without squinting. Smaller takes it back.
   - If you have both an iPhone and an Android phone, do P1 and P2 on both, and note each in the
     Device column.
3. **P3. Standing still.** With the full-screen phone up, push the thumbstick and press jump.
   Then do the same on the bike (5.9, O4).
   - **Good:** the character doesn't move, the camera doesn't spin, and the bike rolls to a stop
     without you getting off. Both controls come back when you close the phone.
4. **P4. Reading every app.** With the phone upright, open each app once and scroll it: Grind
   Line, Bank, Maps, Contacts, Shopping, Inventory, Home, Community, Messages, Garage, Skills and
   Wallpapers (5.10, 5.2). An app above your level shows its level instead, which is fine.
   - **Good:** readable at arm's length, nothing cut off apart from the inbox previews (cut off on
     purpose), buttons easy to hit, lists scroll and pictures load.
5. **P5. Turning mid-use.** Open Shopping, scroll halfway down, and turn the phone.
   - **Good:** the same screen, at about the same place.
6. **P6. Calls.** Wait for a call while holding the phone sideways, then another with the in-game
   phone upright. Answer one and decline one (5.11).
   - **Good:** the game never turns by itself for a call. Answer and Decline are easy to reach.
   - Answering starts the job: you can do it as J1 below.
7. **P7. Set up for later.** Set 🔄 Rotate to Off and 🔍 Bigger phone to On. They're checked
   after you rejoin (X2).

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| P1 | Rotation lock off: upright and back (5.8) | | | |
| P2 | Rotation lock on: stays sideways, Bigger phone readable (5.8) | | | |
| P3 | Full-screen phone: no movement, on foot or on the bike (5.9, O4) | | | |
| P4 | All 12 apps readable and tappable (5.10, 5.2) | | | |
| P5 | Turning mid-scroll keeps the place | | | |
| P6 | Calls sideways and upright; Answer and Decline (5.11) | | | |
| P7 | Rotate Off and Bigger phone On, set for X2 | | | |

## 3. Maplewood jobs (about 6 minutes)

**First, dress for R9:** put on the Canvas Backpack and the Hi-Vis Work Vest. Keep them on for the
job, the ride and the drive. The result goes in section 8.

1. **J1. A job with tools:** mowing, gardening, washing or the hose. Take a reading during the
   work (reading 3) (5.4, O5).
   - **Good:** the tools look and move as before, the work counts, and you're paid with one Bank
     entry. Nothing clips badly on your dressed avatar (2.4).
2. **J2. A single delivery on the bike:** grocery, Threads or Hardware (O18).
   - **Good:** you ride to the counter and on to the door, and the bag rides in the basket. It
     isn't handed over from the bike: you get off at the door. Pay and tip as usual.
3. **J3. If you're offered House Cleaning at 12 Oak Ln** (5.6). You can set Preferred Work to
   Cleaning in the Grind Line app to make it likelier.
   - **Good:** every piece of trash can be reached and collected.
4. **J4. Main Street for a minute.** Stop in front of the shops and take reading 2 (O5).
   - **Good:** walkers and residents walk normally, and cars drive and stop at the junctions.
5. **J5. The yellow trail** from inside your apartment to a job (O20).
   - **Good:** the trail appears every time.

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| J1 | A job with tools, dressed (5.4, O5, 2.4) | | | |
| J2 | A delivery on the bike (O18) | | | |
| J3 | House Cleaning at 12 Oak Ln, if offered (5.6) | | | |
| J4 | Main Street: walkers, residents and traffic (O5) | | | |
| J5 | The trail from inside the apartment (O20) | | | |

## 4. Travel to Westbridge (about 6 minutes on the bike, 9 with T6 and T8)

Ride from Main Street up Maple Ave and over the town line onto Westbridge Boulevard, in the
right-hand bike lane, then on to Gateway Drive. From there, go on up the Boulevard to Town Hall
(T7), then back to Gateway Drive for Commerce Park.

1. **T1. The town line** (Q-W1, Q-W6). Take reading 4 there.
   - **Good:** one continuous street, with no step, gap or bump and nothing to catch on. The lawn
     beside the walk is level, with no dark trench. The green lane leads into the solid lane with
     a bicycle and an arrow.
2. **T2. Westbridge loading ahead of you** (Q2, P3).
   - **Good:** no buildings or trees pop in close by, and the skyline is always there.
3. **T3. Street-name signs** at the Boulevard's corners (Q-W2).
   - **Good:** readable as you come up to each corner, and nothing in the bike lane or the
     sidewalk.
4. **T4. The bicycle's steering**, the whole way, with the thumbstick held straight (Q-B2).
   - **Good:** the bike never turns sharply on its own.
   - **If it does:** a "Bike turn recorded" notice appears. Type `/console` in chat, open Log →
     Client, and screenshot the `[BikeTurn]` lines. Note what your other thumb was doing.
5. **T5. The floating labels** (Q-W5, Q-T10).
   - **Good:** no floating labels anywhere. The Maple Creek, Maple Creek Trail, Commerce Park and
     Service Road labels are gone (Q-W5), and since version 87 so are the planning labels over
     the unbuilt sites (Q-T10). Street-name signs and building signs stay.
6. **T6. Maple Creek Trail, if there's time** (Q-T1). It runs beside the creek and passes the
   bridge. Ride along it for about a minute, then back the other way.
   - **Good:**
     - the trees stand back from the path, and no branch or leaves hang into the riding path;
     - no tree blocks your view as the camera follows you;
     - nothing to catch on;
     - it still looks like a natural, planted greenway.
7. At the Boulevard and Gateway Drive, take reading 5.
8. **T7. Town Hall** (Q-T5; Mrs. Bennett's path). Ride on up the Boulevard to Town Hall, on the
   Commons by Commons Lake (you rode past it on December 17). Get off at the front steps and walk
   in.
   - **Good:**
     - reception, municipal services, records and the corridors are evenly and warmly lit;
     - the directional sign no longer blocks the door behind the Town Hall sign;
     - the reception sign is properly mounted, and the ramp and its landing are easy to walk;
     - every door works, and nothing is in the way of walking in.
9. **T8. The Enterprise Center, if there's time** (for your review). It stands at the north end of
   the Boulevard, facing down it. Ride up to the turning circle in front of it, then back to
   Gateway Drive.
   - **Look for:** the limestone podium, the glass tower between limestone fins, and the lantern
     crown with its bronze spire (picture 28, as you approved it).
   - **Good:** the frame rate stays steady as it comes into view. Write the Mem and the FPS in the
     notes.

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| T1 | The town line, in the bike lane (Q-W1, Q-W6) | | | |
| T2 | Nothing pops in close by (Q2, P3) | | | |
| T3 | Street-name signs readable (Q-W2) | | | |
| T4 | No hard left turns on the bike (Q-B2) | | | |
| T5 | No floating labels anywhere (Q-W5, Q-T10) | | | |
| T6 | Maple Creek Trail: trees back from the path, both ways (Q-T1), if there's time | | | |
| T7 | Town Hall: lit evenly, signs, ramp, doors (Q-T5) | | | |
| T8 | The Enterprise Center: your review; Mem and FPS in notes, if there's time | | | |

## 5. Commerce Park (about 11 minutes)

Turn left onto Gateway Drive, toward Commerce Park, and ride it to its west end first (C1). Then
visit the buildings. The order below is a suggestion: use the street signs, or Maps, to find them,
and finish on Commerce Way, ready for Motor Row. For each building, ride round the outside, then
walk in the front door and through to the warehouse or the back (Q1). Allow about a minute each.

**Good, for every building:** a steady frame rate, no stutter as you walk in, nothing to catch on in
the doorways, and memory that falls again after you leave (streaming lets go of what you leave
behind).

1. **C1. Gateway Drive's west end** (Q-W3).
   - **Good:** it looks finished: the sidewalk runs round the end, with the sign and the trees,
     and there's no bare road edge.
2. **C2. Star Laundry** (Q-T4; Mrs. Chen's path). Take reading 6 on the wash floor, where the GPU
   was highest on December 17. Then walk every walkway, through every door, and between the
   machines and the staging.
   - **Good:** nothing to squeeze past or catch on anywhere (the doors were opened and furniture
     taken out in version 87).
3. **C3. Brightwater Linen.**
4. **C4. WB Produce.**
5. **C5. Keystone Foods.**
6. **C6. The Copper Spoon**, the kitchen hall and the tasting room. Take reading 7 here (the
   highest memory on December 17).
7. **C7. Sawyer Lumber & Building Supply.**
8. **C8. Lakeside Event Rentals**, up its stair to the planning studio.
9. **C9. Junction Freight & Parcel.** Visit the parcel counter, the sort floor and the stair to
   the control room. From the truck court, go down into the well and up the drivers' steps. Ride
   the courier lane on the bike. Take reading 8 on the sort floor.
10. **C10. The docks** along the Service Road and in the truck wells (Q-W4).
    - **Good:** concrete in front of every dock and in every well, with no lawn.
11. **C11. Sign lettering:** ride along Commerce Way and the Service Road, and look across
    Commerce Park from the Loop (Q3).
    - **Good:** small lettering fades in and out without you noticing. Business names, the
      monuments, and street, parking and truck-route signs are there whenever they're readable.
12. **If there's time,** look at the Transportation & Logistics Academy from the Loop (west).

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| C1 | Gateway Drive's west end (Q-W3) | | | |
| C2 | Star Laundry (Q1), and walking room everywhere (Q-T4) | | | |
| C3 | Brightwater Linen (Q1) | | | |
| C4 | WB Produce (Q1) | | | |
| C5 | Keystone Foods (Q1) | | | |
| C6 | The Copper Spoon (Q1) | | | |
| C7 | Sawyer (Q1) | | | |
| C8 | Lakeside, with the stair (Q1) | | | |
| C9 | Junction: stairs, well, steps, courier lane (Q1) | | | |
| C10 | Concrete at every dock (Q-W4) | | | |
| C11 | Sign lettering with no visible pop (Q3) | | | |

## 6. Motor Row's seven businesses (about 9 minutes)

Ride east along Commerce Way, across the Boulevard, into Motor Row. At the Loop (east), by the
Commerce Way crossing, turn toward Gateway Drive. Then come back west along Gateway Drive. That
takes you past all seven businesses in order.

**Nothing in Motor Row works as a job yet.** There are no prompts at the desks or bays, and that's
expected. The wash tunnel and Premier's turntable don't move: they're built ready to animate later.

**Good, for every business:** a steady frame rate, no stutter as you walk in or come round the
corner, nothing popping in close by, the signs readable, nothing to catch on at the doors or the
driveways, and the vehicles looking right (not grey, not floating).

1. **M1. Westbridge Auto Service** (Commerce Way). Before going in, stop on Commerce Way facing
   the building and take reading 9. This is the heaviest street view in Studio. Then walk in, past
   the service advisor and into the repair bays, and look at the seven yard spaces and the painted
   turning area.
2. **M2. Motor Row Collision & Recovery** (Commerce Way). Walk in through the waiting area and the
   repair bays, and look at the paint booth and the yard. The tow trucks have no roof fairing on
   the cab, which is intended.
3. **M3. Westbridge Commercial Motors** (the Loop, east side). Look at the grey masonry showroom
   with its yellow band, the trucks in their colours and the truck shop. The day cab is white:
   that's accepted until a masked day cab exists.
4. **M4. Precision Auto Spa** (the Loop, east side). Look at the pay lanes, the wash tunnel, the
   vacuum spaces and the detailing bays.
5. **M5. Westbridge Travel Center** (at the Loop and Gateway Drive). Look at the fuel canopies,
   the truck parking (the rigs are white, blue, and red with Keystone's livery) and the store
   inside.
6. **M6. Economy Motors** (Gateway Drive). Stop on Gateway Drive facing the cars and take reading
   10. This view has the most draw calls in Westbridge. Then walk round the 13 cars on show, under
   the canopy and into the sales floor and the prep bays.
7. **M7. Premier Automotive** (Gateway Drive).
   - From up Gateway Drive, PREMIER on the granite monument should be whole and bold. On the
     travertine wall it's charcoal.
   - Walk into the glass showroom and take reading 11 in the middle of it. This is the heaviest
     indoor view in Studio.
   - Then go to the walnut lounge and the coffee bar, the two lit plinths and the handover bay.
8. **M8. Motor Row's streets.**
   - **Good:**
     - The walks are continuous, and the driveway crossings are level and striped.
     - The red planning film over the district is gone.
     - The street-name signs stand at the corners.
     - The lamp posts and signs leave the walks clear.

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| M1 | Auto Service, with reading 9 from Commerce Way | | | |
| M2 | Collision & Recovery | | | |
| M3 | Commercial Motors | | | |
| M4 | Precision Auto Spa | | | |
| M5 | Travel Center | | | |
| M6 | Economy Motors, with reading 10 from Gateway Drive | | | |
| M7 | Premier Automotive: sign, showroom with reading 11, lounge | | | |
| M8 | Motor Row's walks, crossings and signs | | | |

There are no checklist rows for Motor Row on a phone yet. QA adds these eight rows to the master
checklist with your results.

## 7. Vehicles (about 6 minutes)

The bike's steering was checked on the ride (T4). This section is the work pickup, through the test
panel, and the bike beside it (Q-T6). Come here on the bike. Your account is on the testers' list,
so **Drive test** shows at the top right. If it doesn't, note that and skip V1 to V6.

**Open regression (2026-12-19): on version 87, skip V1 to V6.** Getting into the pickup on a
well-used save like yours stops halfway, leaving you seated with no Gas, Brake or Get out. A
player's attributes have run out of room (1,024 bytes), so a new one written while getting in is
refused. Tapping Get out while reversing does the same.
- **Both are fixed in Studio, not yet published,** with their own retest:
  [DRIVING_REGRESSION_RETEST.md](DRIVING_REGRESSION_RETEST.md).
- **If you do get in on version 87:** use the Roblox menu → Reset Character to get out.
- **Run V1 to V6 again once the fix is published.** Stop fully before tapping Get out.
- **If Gas and Brake are ever not on screen at all,** take a screenshot, and note whether a
  keyboard or controller is connected.

1. **V1. Spawning, and getting in from the bike** (Q-T6). At the Travel Center's truck parking,
   where the ground is open, tap Drive test → Spawn beside you: Work Pickup. Then ride the bike
   right up to the driver's door and tap Drive. In version 86 this could leave the bike parked on
   the cab's roof.
   - **Good:** the pickup is parked on level ground, and Drive is easy to tap. You get off the bike
     and into the pickup, and the bike stands on the ground beside it.
   - Don't use Test sites to get here. It moves you instantly, which skips the loading you're
     checking.
2. **V2. Driving.** Drive along the Loop (east) at the limit, through a junction slowly, and back
   into a truck space.
   - **Good:**
     - The steering slider, Gas and Brake feel right, and nothing covers them.
     - The ◀ ▶ Lights Horn Reset buttons and Get out are reachable with a thumb.
     - Corners and braking feel as approved.
     - As you drive off, the bike stays where you left it. It never floats, or rides along with
       the pickup.
   - Take reading 12 while driving, from the readout's **frame** figure (16.7 ms is 60 FPS).
3. **V3. A call while driving** (stay on duty; if no call comes in a couple of minutes, mark it
   "–").
   - **Good:** a slim bar at the top shows the caller, the pay and the job, with Answer and
     Decline. The phone stays down and you keep control.
4. **V4. The readout** at the end of the drive, before you get out. It shows only while you're seated,
   in the strip under the driving controls.
   - **Good:** corrections 0, stops 0, fixes 0. A few stalls on mobile data are
     fine.
5. **V5. The bike while you're seated** (Q-T6). Still in the driver's seat, open the phone's
   Garage and try to ride or fetch the bike.
   - **Good:** it says "Get out of the vehicle first", and the bike doesn't move.
6. **V6. Back on the bike.** Tap Get out, then Drive test → Remove. Walk to the bike and ride off.
   - **Good:** the bike is on the ground where you left it, and getting on works as usual.

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| V1 | Spawn, and get in from the bike: the bike stays on the ground (Q-T6) | | | |
| V2 | Driving the Loop and backing into a space; the bike stays put; reading 12 | | | |
| V3 | A call while driving: the slim bar | | | |
| V4 | Readout: corrections, stops and fixes all 0 | | | |
| V5 | Seated: "Get out of the vehicle first" for the bike (Q-T6) | | | |
| V6 | Get out, Remove, and back on the bike (Q-T6) | | | |

## 8. Clothing, Part R (about 8 minutes)

Fashion's checks after the F07.3 repairs (master checklist, Part R). R7 needs a second player, and
R10 is already done: you approved the ten meshes, and they're in version 80.

**This is the retest of the version 86 failure (fixed in version 87).** On version 86 your outfit
didn't go on, and the Wardrobe still said Wearing. Fashion found the cause: the outfit was written
as a list longer than Roblox's new 50-character limit, so dressing stopped before any piece went
on. Version 87 writes it in a short code, and the Wardrobe and Shopping say "✓ Wearing" only for
what's actually on your character. Do the whole section, starting with R12.

1. **R12. A whole outfit first.** Put on a cap, sunglasses, a top, the vest, jeans, runners, the
   backpack and the watch. Then open the Wardrobe, and look at both logs as in J-L4.
   - **Good:**
     - every piece is on your character, and the Wardrobe says "✓ Wearing" for each;
     - if a saved piece isn't on, the Wardrobe says so and offers **Put on again**, which puts it
       back;
     - no "exceeds 50 character limit" in either log (L1).
2. **R1. Buy a Threads top** you don't own, in Shopping's Clothing tab.
   - **Good:** buying doesn't put it on. The purchase card offers **Wear it now**: tapping it puts
     the top on, and Done leaves your clothes as they were.
3. **R2. Wear a top over your own avatar's clothes**, then tap My own avatar in the Wardrobe.
   - **Good:** the whole top shows at once, arms included, with no see-through torso. Your own
     clothes come back.
4. **R3. Tap Wear on several pieces quickly.**
   - **Good:** "One moment: still changing your outfit", then one complete outfit.
5. **R4. Only with a realistic (modern) avatar:** open a classic top or pants. Otherwise mark it
   "–". Your own avatar isn't one: Fashion checked that its body takes classic tops and pants.
   - **Good:** "Can't show on your avatar", with no try-on, buy or wear. Owned ones stay in the
     Wardrobe as "Saved, can't show here", with Take off only. 3D pieces still work.
6. **R5. Hats.** Try the cap, the beanie and, if you have it, the Professional Cap. Switch between
   Hide my hair and Keep my hair, then take the hat off.
   - **Good:** the brim sits above your eyes, both hair choices work, and your hair comes back
     exactly.
7. **R6. On mobile data:** done at the end, in X1.
8. **R8. Reset your character** (Roblox menu → Reset Character).
   - **Good:** your whole outfit comes back, and the Wardrobe still says "✓ Wearing" for each piece.
9. **R9. The backpack and vest** you've worn since section 3, on the bike, in the pickup and on
   the job.
   - **Good:** nothing gets in the way, and nothing pokes through the seat.
10. **R11. The ten lighter meshes:** while you're dressed, look closely at the cap, beanie,
    sunglasses, vest, backpack, watch and runners.
    - **Good:** each sits and faces as before. The slight softening on the watch, beanie and Elite
      Runners was accepted.

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| R12 | A whole outfit on, "✓ Wearing" for each; no "exceeds 50 character limit" (L1) | | | |
| R1 | Wear it now after buying | | | |
| R2 | A whole top, no see-through; My own avatar | | | |
| R3 | Several Wear taps: one complete outfit | | | |
| R4 | Modern avatar: "Can't show on your avatar" | | | |
| R5 | Hats and the hair choice | | | |
| R6 | On mobile data (in X1) | | | |
| R8 | Reset brings the whole outfit back | | | |
| R9 | Backpack and vest on the bike, the pickup and a job | | | |
| R11 | The ten lighter meshes look and sit right | | | |

## 9. Wallpapers and prices (about 5 minutes)

1. **W1. Open Wallpapers.** Take reading 13a before you scroll.
   - **Good:** the card at the top reads "In use: <name>. You have N of 71."
2. **W2. The list.** Scroll slowly to the end. Try the chips: All, Owned, then a theme such as
   Animals.
   - **Good:**
     - Pictures load as they come onto the screen, with no tile left blank.
     - Each chip shows only its own designs, and sections with nothing in them are hidden.
     - Scrolling stays smooth.
   - At the end of the list, take reading 13b.
3. **W3. The preview.** Tap a picture, then Back.
   - **Good:** the small picture shows at once, then the sharp full picture covers it. Back
     returns you to the same place in the list.
4. **W4. Price labels.**
   - **Good:** free ones say Free, cash ones say $300, and Robux ones show **Roblox's Robux icon**
     and 5. "R$" appears nowhere. The one in use has a green outline and "In use".
5. **W5. The Robux section.** Look at its line, then open one Robux design.
   - **Good:** the line reads "(icon) 5 each, through Roblox. Buy once, keep it." The button reads
     "Buy for (icon) 5". The icon is drawn properly, not a box or a question mark.
6. **W6. Use a free one.** Close the phone, open it again, then switch back to the one you had.
   - **Good:** it fills the home screen. The clock, the Bank card and the app names stay readable
     over it.
7. **W7. Tap Buy on a Robux design to see what Roblox shows, then Cancel.** Don't confirm: it
   spends real Robux, and a receipt can't be tested here anyway.
   - **Expected in the test copy:** Roblox probably says the item isn't available, because the
     products belong to the live game. Write down exactly what it says. If it shows a normal
     purchase prompt instead, note that too.
8. **W8. Prices elsewhere.** Glance through Shopping.
   - **Good:** cash prices show $, and nothing anywhere shows "R$". If a level-up card appears
     today, it follows the same rule.
9. **Optional, with spare cash:** buy one cash wallpaper.
   - **Good:** $300 is taken once, with a Bank entry "Wallpaper Purchase: <name>".
10. Close the phone. After 30 seconds, take reading 14.

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| W1 | "You have N of 71" | | | |
| W2 | Lazy pictures, chips, smooth scroll to the end | | | |
| W3 | Preview sharpens; Back keeps your place | | | |
| W4 | Free, $300 and the Robux icon; no "R$" | | | |
| W5 | The Robux line and "Buy for (icon) 5" | | | |
| W6 | A wallpaper on the home screen stays readable | | | |
| W7 | What Roblox shows for a Robux Buy (then Cancel) | | | |
| W8 | No "R$" anywhere else | | | |
| W-cash | Optional: a cash wallpaper, charged once | | | |

## 10. Leaving and rejoining (about 3 minutes)

1. **X1. Warm join on mobile data.** Leave the game, turn Wi-Fi off and rejoin straight away. Time
   it as in J-L1, then put on a Threads piece at once (R6).
   - **Good:** the piece shows "Loading…" and then goes on, or says it's still loading and to try
     again. You're never half-dressed. Record the times in the loading sheet.
2. **X2. The phone settings** (5.12). Open the phone.
   - **Good:** Rotate is still Off and Bigger phone still On, as you left them in P7. Set them back
     the way you like them.
3. **X3. What you had.**
   - **Good:** your outfit and hair choice, the wallpaper in use, and any purchase from today are
     all as you left them, and nothing is doubled.

| # | Check | Pass / Fail | Notes | Device |
|---|---|---|---|---|
| X1 | Warm join on mobile data; wearing at once (R6) | | | |
| X2 | Rotate and Bigger phone kept (5.12) | | | |
| X3 | Outfit, hair, wallpaper and purchases kept | | | |

## 11. Readings and loading

**At each reading:** stand still, look round slowly for 10 seconds, then write down the figures.
Tap a stat to see its graph: orange or red bars are slow frames. Note whether they are brief, or
constant for 10 seconds or more.

**For comparison, your December 17 ride round Commerce Park** gave:
- memory 1,169 to 1,211 MB, falling as you rode;
- CPU 15.4 to 17.3 ms and GPU 13.2 to 15.5 ms a frame, about 58 to 60 FPS;
- ping 33 to 34 ms.

**Good:**
- 30 FPS or better everywhere, ideally close to December 17's 58 to 60;
- no slow frames lasting 10 seconds or more;
- memory that falls again after you leave an area, rather than only climbing;
- no crash or forced quit.

**Readings sheet:**

| # | Where | Mem (MB) | CPU (ms) | GPU (ms) | FPS | Ping | Slow frames? |
|---|---|---|---|---|---|---|---|
| 1 | Inside your studio, after joining | | | | | | |
| 2 | Main Street, in front of the shops | | | | | | |
| 3 | During the Maplewood job | | | | | | |
| 4 | The town line | | | | | | |
| 5 | The Boulevard at Gateway Drive | | | | | | |
| 6 | Star Laundry's wash floor | | | | | | |
| 7 | The Copper Spoon | | | | | | |
| 8 | Junction's sort floor | | | | | | |
| 9 | Auto Service, from Commerce Way | | | | | | |
| 10 | Economy Motors, from Gateway Drive | | | | | | |
| 11 | Premier Automotive's showroom | | | | | | |
| 12 | Driving the pickup on the Loop (the readout's frame time) | | | | | | |
| 13a | Wallpapers app, top of the list | | | | | | |
| 13b | Wallpapers app, end of the list | | | | | | |
| 14 | 30 s after closing the phone | | | | | | |

In Studio, scrolling the wallpapers to the end added about 100 MB of texture memory. Readings 13a,
13b and 14 show what it is on a phone, and whether it's given back.

**Loading sheet** (seconds from tapping Play):

| Join | Can walk | Furniture in the studio | Outfit on | First call | Wi-Fi or data |
|---|---|---|---|---|---|
| Cold (J-L1) | | | | | |
| Warm (X1) | | | | | |

**Also note, in a line or two:**
- whether the phone got warm, and the battery level at the end;
- anything that felt slower than on December 17;
- any moment the game froze, even briefly, and where you were.

## Sending the results

Send the filled-in tables, both sheets and any screenshots back through Executive Development. QA
marks the master testing checklist only from what you report: a check you didn't see stays open.
QA also adds the Motor Row rows (M1 to M8) and files each failure with the department that owns
it.

## The checklist pass before the Levels 1–30 playtest (QA's plan)

Milestones now follow finished work, not dates (your direction, 2026-12-19). The private playtest
of Levels 1–30 has no fixed date, and nothing is cut to meet one. Each step below starts when the
work it checks is finished, not on a day. This is QA's part, as a short plan for approval.

**After this session (no Studio time needed):**
1. Fold this playtest's results into the master checklist, and list a retest for every failure
   fixed since.
2. Sort every open row into three groups: blocks the private playtest, checked at the content
   freeze, or after the playtest. The sorting follows your scope decision.
3. Collect each department's own checks for its new content as each piece is finished, and all of
   them before the content freeze, when field names stop changing.
   - Department 12: the phone kit, the home screen, charcoal Shopping, Phone Studio and Wallet.
   - Fashion: the 22 items.
   - Transportation & Logistics: the sedan and SUV.
   - Gameplay Development: Level 11 onward, if it's in scope.
   - World and Residential Development: their buildings.
4. Write a shorter phone script for the freeze pass: the new content, plus a retest of this
   session's failures and of the heaviest views.

**As each correction on Level 11's path is saved (roadmap section 13):**

QA reads the fixing department's report and pictures straight away. Each correction is then checked
on the phone in the next phone session, and again in the freeze phone pass.

**In version 87:** Q-T4 (C2), Q-T5 (T7) and Q-T6 (V1, V5 and V6) are in this script, and so are
Q-T1 (T6) and Q-T10 (T5). Q-T9 isn't in version 87.
- **Q-T5, Town Hall** (World; Mrs. Bennett's path). Walk in on foot.
  - Reception, municipal services, records and the corridors are evenly and warmly lit.
  - The world's lighting is unchanged, and Town Hall has 16 lights at most, none casting shadows.
  - The directional sign no longer blocks the door behind the Town Hall sign, and the reception
    sign is properly mounted.
  - Every door works, and nothing is in the way of walking in.
- **Q-T6, the floating bicycle** (Transportation & Logistics). Get off the bike and into a pickup
  several times.
  - The bike stays on the ground where you left it. It never floats, and never follows or attaches
    to the pickup.
  - Getting back on works, and the bike is removed when you leave the game.
  - The diagnostics name the bicycle's states apart from the motor vehicle's.
  - The bike's handling and the driving are unchanged.
  - The repeat-route laps cover it as well.
- **Q-T9, Express Wash's lit trim** (Executive Development; Mr. Delgado's path). Look from the
  Loop.
  - The blue neon outline and the teal surround read as one smooth line, with no breaks at the
    joints or where the arc meets the posts.
  - The Auto Spa still has 16 lights, none casting shadows.
- **Q-T4, Star Laundry's walking clearance** (World; Mrs. Chen's path).
  - Walk every walkway, through every door, and between the machines and the staging, with nothing
    to squeeze past or catch on.
  - Each piece taken out is in `ServerStorage.GreyboxReplaced`, listed with pictures from before
    and after.

**At the first version-6 publication: saved progress past Level 10** (roadmap risk 7).
- This runs at the first Grind Line Test publication with the level cap (data version 6). That
  publication needs Gameplay's verification and your approval, and has no date.
- Your version 87 tests (this script and the repeat-route test) come before it.
- **The full check is in [SAVE_FORMAT_V6_CHECK.md](SAVE_FORMAT_V6_CHECK.md).** It covers your seven
  safeguards: the migration, protection on failure, everything preserved, no duplicates, repeated
  joins and shutdowns, the recovery procedure, and rollback.
  - **Part A:** Gameplay's automated tests.
  - **Part B:** a Studio rehearsal on a version 5 save made in the play. Studio can't read your
    save, and Gameplay's Studio-only start for it isn't built yet.
  - **Part C:** your phone on publication day: what you write down first, shutting down the old
    servers, then rejoins, a reset, a full shutdown and a second device.
  - **Parts D and E:** the recovery procedure and the rollback decision, both settled before you
    approve the publication.
- **No rollback by republishing alone.** Once saves are on version 6, older builds can't load them,
  so a failure here is fixed forward. That's why it's checked before any other phone test on that
  build.

**Level 11, once it works end to end:**
1. **Gameplay tests it first,** in Studio, from Level 10 to a finished Level 11 job and its pay.
   QA reads Gameplay's report and pictures before anything goes to your phone.
2. **Then you, on your phone,** when Executive Development asks you to play it, on the Grind Line
   Test build it names. Level 11 needs the level cap, so that build is version 6 or later: if it's
   the first one, the save-move check above comes first.
   - You reach Level 11, and it unlocks what Gameplay's report says it unlocks.
   - A Level 11 call, from accepting it to the job's pay, works with the controls you use in
     Maplewood.
   - The call card shows the job's fixed pay. The job pays it once, with the quality tip, as in
     Maplewood (roadmap section 0).
   - Accepting a call and then abandoning it earns nothing, so no reward can be collected by
     accepting and abandoning calls.
   - Missing or declining a new customer's call never stops you meeting that customer later.
   - Readings at the new job's places, on the readings sheet in section 11.
3. **Each later level** is checked the same way once it works end to end: Gameplay first, then you.

**When building stops (the content freeze):** the repeat-route test again, in Studio (Executive
Development) and on your phone, compared with the version 87 runs (REPEAT_ROUTE_TEST.md).

**At the content freeze:**
1. **The freeze save.** Executive Development makes one coordinated save, and QA records its
   version and file list.
2. **Automated and read-only checks** (QA, in a booked Studio slot):
   - `lune run tests/run.luau` passes.
   - Every game script and Westbridge builder in Studio matches the repository.
   - No test objects are left in the place.
   - No attribute string longer than 50 characters on any instance (the same scan Executive
     Development runs).
   - Lights casting shadows and each district's part count are unchanged, or explained.
   - The testers' list is still set.
3. **One Studio playtest** (one player, then stopped):
   - **Studio never uses your save.** With API access off (your setting), every Studio play starts
     from a new in-memory save that's gone when the play stops. Nothing done in Studio reaches your
     phone. Set up what a check needs in the play, with the DEV panel. Anything that needs your
     own save is checked on Grind Line Test. Studio results and phone results come from separate
     saves, and each is reported as one or the other;
   - spawn, the first call, every app opening, no script errors;
   - the log checks (master checklist L1, L2 and L3): no "Removed invalid attribute" in the Output
     as Play starts, and no "exceeds 50 character limit" or "Attribute total payload exceeds 1024
     bytes" during the playtest. L3 needs an existing player's setup: a blank Studio save hides it;
   - the new content's Studio checks;
   - PerfViews for any new building.
4. **A two-player check:** you and a second player, or Studio's two-player test (Part B). Cover
   jobs at the same time, one job per house, seeing each other's clothing and vehicles, and ride
   requests. The private playtest will have several players at once.
5. **The phone pass** (you, 30 to 40 minutes) on the freeze build, published to Grind Line Test.
   - QA recommends publishing the freeze build as soon as steps 2 and 3 pass, so the phone pass
     isn't left waiting and fixes start sooner.
   - That's for you and Executive Development to decide.

**After the freeze phone pass:**
1. **Triage.** Every failure gets an owner and a call: blocks the private playtest, or not.
2. **The report** goes to Executive Development the same day.
3. **Until the playtest:** fixes only. Each fix is retested on the release candidate.

**Exit criteria (proposed):**
- no critical defect open;
- every check in the private playtest's scope passed, or accepted by you;
- all tests pass, and Studio matches the repository;
- phone frame rate in the same places no worse than this session's.
