# Level 15 in Studio, switched off: QA's check (item 20)

QA, 2026-12-28. Level 15's 31 scripts sit in Studio on top of version 152, with `LEVEL_15 = false`. Gameplay
asked for four checks with the switch left off. This was one Play on the iPhone 17 Pro, held sideways, with
the usual avatar, raised to Level 14 with DevAction SetLevel. Nothing was switched on, edited or saved.

**Result: all four checks pass.** Each line below comes from probe output or a picture taken in this Play.

## Before and after, in Edit

| | Before the Play | After the Play |
|---|---|---|
| Scripts (ReplicatedStorage, ServerScriptService, StarterPlayer, ServerStorage, StarterGui) | 514 | 514 |
| Sample hash (every 7th byte of their sources) | 1355627575 | 1355627575 |
| `Config/Levels` | `LEVEL_15 = false` | `LEVEL_15 = false` |
| QA_ / GP_ objects | 0 | 0 |
| Lighting.GlobalShadows | true | true |

The device simulator was set to the 17 Pro in Edit for the Play. It was put back on "default" (LandscapeRight)
afterwards.

In the running client: `Levels.LEVEL_15` false. Sawyer's parking painting unlocks at 17. Club Plaza Care is
pending.

## 1. Older jobs ring, play and pay as in version 152: pass

Eight jobs were rung with DevAction RingJob and accepted with CallAction. Each was finished with FinishJob and
paid. Every pay, XP figure and place matches version 152's config (Gameplay's `base/` copies):

| Job | Pay | XP | Place |
|---|---|---|---|
| Threads Delivery | $45 | 20 | (138, −55) |
| Floor Sweeping | $45 | 20 | (49, −49) |
| Hardware Delivery | $45 | 20 | (212, −53) |
| Market Restock | $315 | 205 | (−511, −476) |
| Dry Goods Run | $315 | 225 | (−541, −586) |
| Spa Windows | $220 | 165 | (659, −537) |
| Willow Yard One | $190 | 150 | (−512, −1092) |
| Fleet Wash Route | $345 | 245 | (−221, −850) |

Threads Delivery was also played by hand:
- picked up at the Threads counter;
- walked out of the shop and on to 14 Oak Ln's front door: 64 waypoints, no stalls, 62.3 s;
- paid $45, 20 XP, no tip, quality 85. It was late against its 29 s due time, because the walk was slow.

Not checked: any job on the iPhone 7.

## 2. The forklift course begun while a run gathers: pass

The test ran three times. The first time didn't count: the run club's gather ran out while the level-up card
from SetLevel was still open. The gather was then restarted with DevAction StartEvent RunningClub "now".

- **Banner during the course: off.** The banner was showing while the run gathered ("… gathering at the
  Maplewood Park fountain · 0:58"). The 'Forklift course' prompt was tapped and the card opened, then Start.
  From then on the banner stayed off, while GetEvents still said Gathering. The task line read "Drive round the
  cones and stop 0/4" with nothing over it. Picture: L15_course_during_gather.
- **Leave at the first tap: yes.** Tapping the task line opened the card. Leave sat at (452, 86) with no banner
  over it, and one tap ended the course ("The stages you passed are kept"). This happened twice, one tap each
  time. One attempt doesn't count: my probe took longer than the card's few seconds open, so the card had
  closed before the tap landed.
- **Banner back afterwards: yes.** After the third run, the banner showed again as soon as the course ended:
  "… gathering at the Maplewood Park fountain · 0:34". Picture: L15_banner_back. (After the second run the
  gather had already turned into the run itself, so there was no banner to come back.)

## 3. In a Drive test vehicle during a forklift job, "Go to the forklift and press Drive": pass

Steps, at Westbridge Produce:
- Chose "Put the Delivery Away (Produce)" in the Drive test panel. With no test vehicle, the line "Go to the
  forklift and press Drive" showed, as intended.
- Spawned a "Work pickup" as the test vehicle. The server's update changed to task nil, current WorkPickup, and
  the line went.
- Got in by its prompt.
- Rang Put Away and accepted it (Mr. Ortiz, $375).
- Opened the job card.

The card ("Put the Delivery Away · Mr. Ortiz", with Quit) is clear: no Drive line across it. Picture:
L15_test_pickup_job_card. I got in by the passenger seat, but the server picks the line from the test vehicle
alone, not the seat.

Small things on the way. All are testers only, and none is new to Level 15:
- At Produce's entrance, "Work pickup" said "No clear spot beside you". It worked a few studs away, on the bike
  lane.
- The panel closes after "Work pickup" is tapped, so the next row needs the panel opened again.
- A forklift test can't be chosen while a Put Away job holds that forklift ("No forklift free there now").
- "Park a Work pickup beside you" parks an obstacle, not the test vehicle. That is easy to mix up, and I did.

## 4. Shopping's mowers show nothing of Level 15: pass

What Shopping showed:
- The home page: "New at Level 14: 1 new product, Paint Sprayer".
- Equipment: 15 products, none from Level 15.
- The Wide-Deck Mower's page (viewed only; Buy wasn't touched): "Used on" lists 20 jobs. That is exactly
  version 152's mower list, Lawn Mowing through South Green and Lake Path. "Town Hall Lawn" on it is the older
  TownHallLawn job.

None of Level 15's job names appear:
- Willow Crescent: Yards 1 to 3, Yards 4 to 6 and Yards 7 to 9;
- Oak Lane: All Four Front Yards;
- Birch Court: All Four Front Yards;
- Club Plaza Care;
- Lawn, Leaves and All 20 Windows.

Nothing was bought.

## Console

Besides the usual Studio lines (no API access, texture packs, missing asset hashes), there is one new item
for Gameplay. At start, five warnings say that Collins and Langford offer the Level 15 yard jobs, but their
places have no site for those jobs yet:

    [JobService] Collins offers OakLaneYards but Community Center has no OakLaneYards site

The same warning appears for BirchCourtYards and for Langford's three Willow Yards jobs at Fernway Property
Care. Those jobs are pending while the switch is off, and none rang, so this is noise rather than a fault.
Gameplay may want them quiet while Level 15 is off.

## Not checked

- Any check on the iPhone 7 or the desktop.
- Two clients.
- A real phone.
