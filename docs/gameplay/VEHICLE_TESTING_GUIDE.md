# Driving tests: the private test panel, testers, and the two-player tests (2026-12-18)

This guide is for the standard work pickup, the only driveable vehicle so far. Every other vehicle
stays as it is until you approve the pickup. The development report is
[VEHICLE_GAMEPLAY_M0_M1_REPORT.md](VEHICLE_GAMEPLAY_M0_M1_REPORT.md).

## 1. Where the test panel works

| Where | Who gets the "Drive test" button |
|---|---|
| Studio (Play, or Test → Clients and Servers) | Everyone in the test |
| Grind Line Test | Only the accounts listed in `DriveTesters` (section 2) |
| The Grind Line (live) | No one. The panel and its server side do nothing there |

The DEV panel (jobs, levels, stars) is separate. It only ever appears in Studio, so you won't see it
in Grind Line Test or the live game.

## 2. Adding testers for Grind Line Test

The list of testers is a setting that only the server can read. Players never receive it, and it
isn't in the code or the docs.

1. Find each tester's **user id**: open their Roblox profile in a web browser. The number in the
   address is the id (`roblox.com/users/<this number>/profile`).
2. In Studio, with Grind Line Test open, click **ServerStorage** in the Explorer.
3. In Properties, at the bottom under **Attributes**, click **+**:
   - name: `DriveTesters`
   - type: **string**
   - value: the user ids separated by commas, for example `111111111,222222222` (yours too).
4. Save, then publish to Grind Line Test. The Motor Row session makes the coordinated Studio saves,
   so tell it first (or let it publish for you) to avoid overwriting its work.
5. Testers join a **new** server. Servers that were already running keep the old list.

To remove a tester, delete their id from the value and publish again. To pause all testing, delete
the attribute.

## 3. Using the panel

- Tap **Drive test** at the top right to open or close it.
- **Spawn beside you: Work Pickup** puts the pickup down parked beside you, on level ground clear of
  kerbs and planting. If there is no room, it says so: try a more open spot.
- Walk to the driver's door and tap **Drive**. Other doors say **Get in**.
- **Reset (upright, clear spot)** puts it back on its wheels nearby. **Remove** takes it away.
- **Park a Work Pickup beside you** puts down a parked obstacle (up to three). **Clear obstacles**
  removes them.
- **Test sites** takes you (and your pickup, if you're in it) to one of 14 places on the road.

The readout at the top shows:

| Item | What it means |
|---|---|
| speed · limit | Your speed, and the most the server's checks accept for this vehicle |
| moved by | **this device** while you drive. Anything else while you drive is worth a screenshot |
| ping | Your connection's round trip |
| corrections | Times the server had to put the vehicle right. Expect 0 |
| server stops | Times the server's checks stopped the vehicle. Expect 0 |
| stalls | Times your device went quiet while moving and the server waited for it instead of stopping you. A few on a weak connection are fine |
| control fixes | Times control was handed back to your device. Expect 0 |
| frame | How long each frame takes on your device (16.7 ms is 60 fps, 33 ms is 30 fps) |

## 4. Your phone drive

Use the test sites to get to each area, then drive along the roads there. In each area, drive
slowly through junctions, park, reverse, and drive at the speed limit on a straight.

| Area | Start at | Then |
|---|---|---|
| Maplewood | Maplewood: Main Street | Main Street and the streets off it |
| Westbridge | Westbridge: the Boulevard from the town line | The Boulevard to Gateway Drive, the bike lane and crosswalks, the Commerce Park docks |
| Motor Row | Motor Row: the Travel Center | The truck parking, the Loop (east), Commercial Motors' service bays |

On the phone, check:
- the steering slider, Gas and Brake feel right, and nothing covers them;
- the row of buttons (◀ ▶ Lights Horn Reset) and Get out are reachable with a thumb;
- **a call while driving:** a slim bar appears at the top with the caller, the pay and the job, and
  **Answer** and **Decline** buttons. The phone stays down and you keep control. After you answer,
  the job starts as usual. If you get out while it's still ringing, the phone comes up as it does
  on foot;
- the readout: note any server stops, corrections or control fixes, and the frame time in each
  area.

**The handling, after the retune of 2026-12-18** (the report's follow-up 7). The top speed is now
50, so the readout's limit shows 62. Try:
- **at speed** on the Boulevard: hold Gas to the top, then steer gently, then firmly. The truck
  should bend smoothly into the turn, never swing round;
- **slowing in a turn:** keep the wheel over while braking. The turn should tighten gradually as
  you slow, without a sudden swing;
- **letting go:** lift your thumb mid-turn. The steering should ease back to straight in under
  half a second, and the truck shouldn't pull to either side afterwards;
- **small corrections:** small thumb movements near the middle of the slider should make small
  changes;
- **braking:** a tap slows a little, holding Brake stops firmly and evenly, from 50 in about 43
  studs;
- **pulling away:** smooth, not sluggish: about half the top speed in 2½ seconds;
- **reverse:** back into a truck parking space at the Travel Center, or onto a Commerce Park dock.
  Reverse goes up to 12 studs a second;
- **tight turns** at walking pace: full lock, the same turning circle as before;
- **town corners** (after the steering was loosened, the report's section 8): take a normal
  junction corner at about 20 studs a second, the readout's figure. With the slider all the way
  over the truck should get round without running wide. Then try one at 30: it should still make
  the corner.

## 5. Two-player tests

**Set-up**, either:
- **Grind Line Test:** two accounts in `DriveTesters` (section 2), on two devices; or
- **Studio:** Test → Clients and Servers, 2 players. Everyone is a tester there. Studio's own frame
  rate is low on this computer (see the report), so judge smoothness on real devices.

Player A spawns a pickup and owns it. Player B is the other player.

| # | Test | Steps | Expected |
|---|---|---|---|
| 1 | Seat ownership | B walks round A's pickup | B sees **Get in** at the passenger doors and nothing at the driver's door. Only A sees **Drive** |
| 2 | Ride request: allowed | B taps a passenger door (**Get in**) | B sees "Asked A for a ride". A sees a card, "B would like a ride", with **Allow** and **Not now**. A taps Allow and B sits in the seat they asked for (or the next free one) |
| 3 | Ride request: refused | As 2, A taps **Not now** | B sees "A said no this time" and stays outside |
| 4 | Ride request: no answer | As 2, A ignores the card | The card goes after 25 seconds. B can ask again |
| 5 | Card and controls (A on a phone) | As 2, while A is driving | The card sits above the steering slider and covers no control. A keeps driving while it shows |
| 6 | Passenger ride | A drives with B inside, through a junction and a few turns | On B's screen the pickup moves smoothly with A, no jumps or rubber-banding. B's pedals do nothing; B can only get out |
| 7 | The middle back seat | B asks through either back door while the window seat on that side is taken | B goes in the middle seat |
| 8 | No free seat | Fill every seat, then a third player asks | They see "No free seat" |
| 9 | Getting out | B taps Get out while A is moving, then while A is stopped. Then A taps Get out while moving | B, moving: "Wait until it stops". B, stopped: steps out by their door. A, moving: the pickup brakes to a stop, then A steps out |
| 10 | The driver gets out | A gets out with B still inside | The pickup parks where it is. B stays in and can get out normally |
| 11 | The owner leaves | A removes the pickup from the panel (or leaves the game) with B inside | The pickup goes. B is put out beside where it was |
| 12 | A passenger leaves | B leaves the game while seated | The seat is free again; A drives on normally |
| 13 | Two vehicles, slowly | A and B each spawn a pickup and drive into each other at walking pace: front to front, then side to side | They bump and stop. Neither climbs onto the other, gets stuck inside it, launches or flips |
| 14 | Two vehicles, faster | As 13 at about 30 mph, on an open straight (Westbridge: the Boulevard) | Hard bump, no launch or flip, no "server stops" on either readout. Reset works if one ends up stuck |
| 15 | A parked obstacle | A parks an obstacle (panel) and drives into it gently, then firmly | The parked pickup barely moves and is never pushed away or flipped |
| 16 | People | B walks in front of A's moving pickup | A's pickup brakes gently; B is passed through, never pushed or flung |
| 17 | Phone for passengers | B gets a call while riding | B's phone works as normal (B isn't driving). A's driving isn't affected |

For each test, note: pass or fail, both players' readouts (server stops, corrections, stalls,
control fixes, frame), each device's type, and a screenshot of anything odd.
