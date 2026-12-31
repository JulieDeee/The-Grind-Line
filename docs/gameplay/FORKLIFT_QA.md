# The forklift goes live: what to check (Gameplay, 2026-12-27)

`Levels.FORKLIFTS` is on from the next version (Julie, 2026-12-27: "can you make it live so i can do it on my phone? i am the only one
playing"). For players from Level 14: the course at the T&L Academy, the Certified Forklift Operator credential and three jobs.
`Levels.HOMES_FOR_SALE` stays false, and home buying isn't in Studio.

**In Studio:** one line of Studio's own Config/Levels (not main's whole file), and Transportation & Logistics' ForkliftService and DriveTestController
from main fe0acb8. The sums are in the queue file, item 13.

Two more modules from main came out of Gameplay's turn: HudController and ForkliftController.

## What Gameplay's turn found (2026-12-27, 22:10 to 22:52; Studio's Edit, not saved)

Played on the simulated iPhone 17 Pro, held sideways, with a script driving at a careful pace (hands on real thumbs will be slower).

| | Measured | Paid |
|---|---|---|
| The course | 28, 91 and 67 s: 3 min 5 s of driving, and about 80 studs' walk from the counter | 250 XP and the credential, once |
| Put the Delivery Away (Mr. Ortiz) | 117 s from arrival to pay | $375, 285 XP, tip $75 |
| Bring Out the Orders (Mr. Ortiz) | 107 s, without the careful pauses (at the careful pace the script turned late and touched a pallet, and stopped) | $375, 285 XP, tip $75 |
| Junction Cross-Dock (Mr. Hayes) | 107 s | $315, 245 XP, tip $63 |

- **Works:** the card at the counter; Forward, Up, Down, Horn and Reset by tap; leaving with a pallet on the forks (stages kept, the forklift and its marks gone, walking and
  jumping as usual); getting out inside the trailer, walking back in and leaving (the player comes out by the bay); Continue at the right stage; the parked forklift not doubled on arrival at Produce; quitting
  a job from the seat.
- **Nothing overlaps** among the driving buttons, the task line and the phone button, on the iPhone 17 Pro and the iPhone 7.
- **Fixed in this turn:** the arrow stands over the forklift until the player is in the seat (it stood over the first box, with the player still in the lobby); racks between the camera and
  the forklift fade more surely (both Transportation & Logistics, 298604c); "Abandon Assignment?" opens over the driving buttons (they covered part of "Abandon Job").
- **No call rings during a job or the course,** so there's no strip to check while driving.
- **Not tried:** steering with one thumb while the other holds Forward (one pointer in Studio); Mrs. Ingram's message and the one-time card; a job taken in Maplewood (taken at the Academy instead).
- **Slow in Studio, not the forklift's doing:** 12 to 14 frames a second inside Produce, the Academy's hall and Junction at Studio's saved quality level, 41 with shadows off on the test screen. The times above
  were taken with them off.
- **A testing trap:** Studio's capture and script tools lock the player's camera between calls. It isn't the game: with no calls the camera is back to normal the moment the driver gets out.

**Gameplay tried these first, in its own turn** (Transportation & Logistics' list): the course card, the job bar and the task line clear of the driving buttons, on the
iPhone 17 Pro and iPhone 7; getting out inside the trailer, walking back in and leaving the course (the player comes out by the bay); a job taken in Maplewood, with the
parked forklift and the pallets in the way out of sight on arrival; a call ringing during a forklift job, as the strip at the top, clear of the buttons.

## What the switch opens

| Where | What a player sees |
|---|---|
| Messages | Mrs. Ingram's one message, at Level 14, once the player has met Mrs. Ingram (Mr. Sawyer's introduction). It has the usual Guide button |
| The Academy's enrollment counter | "Forklift course". Below Level 14 the card says "Opens at Level 14" |
| A card, once | The course's one line, no jobs: on the new-level card for a player reaching Level 14, or "New for you" the next time a player who's already there logs on |
| Skills, Career | The credential: not earned, how many stages are passed, or the day it was earned |
| Calls | Mr. Ortiz's two jobs for a certified player, and Mr. Hayes's after one of those. Nobody else is called for them |

## QA's checks

Phone simulator (iPhone 17 Pro, held sideways), Plays only.

| # | Check | It passes when |
|---|---|---|
| 1 | **Leave in the middle of stage 1:** Leave on the course card, then start again at the counter | "The stages you passed are kept", the player is standing on the floor, the forklift and its marks are gone, calls can ring again. It starts at stage 1 |
| 2 | **Leave in the middle of stage 2, with a pallet on the forks,** by walking away: get out and go off the Academy's grounds for 20 seconds | "You left T&L Academy. The stages you passed are kept". The counter's button says Continue, and it starts at stage 2 with all its pallets back |
| 3 | **Leave in the middle of stage 3 by closing the game** and joining again | In Studio each Play is a new save, so this needs the saved copy checked before the player leaves: `Taught.ForkliftOperator` is 2. Otherwise say "not checked" |
| 4 | **Reset the character** while driving | Out of the forklift, walking and jumping as usual, the course ends once they're away 20 seconds, the stages kept |
| 5 | **Finish it** | The certificate, once: the player's name, the day and "+250 XP" (until the save it goes in: "You're a Certified Forklift Operator · +250 XP"). Skills shows it with today's date. Taking it again gives nothing |
| 6 | **Level 14, not certified** | At least 30 calls, or CallService's own list of offers: none of ProducePutAway, ProduceBringOut, JunctionCrossDock |
| 7 | **Level 14, certified** | Mr. Ortiz's two are offered. Junction's isn't until one of them is finished |
| 8 | **Below Level 14** | No message, no calls, and the counter's card has no Start button |
| 9 | **One job, from the answered call to the pay** | $375, 285 XP (Produce); $315, 245 XP (Junction) |
| 10 | **Leave a job half way** | It ends like any other job that's left. The forklift and pallets go, and the player is out of the seat |
| 11 | **The phone while driving** | Opening it, closing it and driving on work. No bike or car can be called to the driver |
| 12 | **The testers' panel** | "Drive test" still gives a forklift, and its tests pay nothing |

**Not possible in Studio by script:** two players in one building, two thumbs on a real phone, and an existing save.
