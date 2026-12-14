# Milestone 11 final testing: your guide (version 509)

Everything left in Milestone 11 fits into **two sessions**:

| Session | Who and what | Time |
|---|---|---|
| **Session 1** | You alone, on your phone | about 60 minutes |
| **Session 2** | Two devices in the same server (you on the PC, your son on a phone, or the other way round) | about 30 minutes |
| **C (optional)** | A streaming comparison. Deferred: best done once Westbridge's greybox exists | about 25 minutes |

Rows marked **(blocker)** decide whether Westbridge can be built on Server Authority and the version 509 baseline. Everything else is needed before the public launch, and is placed here because it costs little at that point. Why each test is a blocker or not: MILESTONE_11_CLOSEOUT.md, section 5.

## Before you start (both sessions)

**The build:** nothing to publish.
- **Version 513** is the published version of the [TESTING] experience. It's the version 509 baseline (restored as 512 on 2026-12-14, then published again), checked by Claude.
- Don't publish from Studio before testing unless Claude asks.

**Your test save.** The shutdown test (Session 1, step 7) needs a delivery route, which needs:
- **Level 5 or more**;
- **the bike**;
- **a basket or rack fitted** in the Garage.

Check this first in the test experience. If your test save doesn't have them, do step 7 in its short form (described there) and tell Claude.

**Phone preparation (important for clean numbers):**
- Turn on **Do Not Disturb**: a real phone call slows Roblox down by itself.
- Close other apps, turn off battery saver, and don't test while charging or when the phone is hot.
- Note the **phone model**, and whether you're on **Wi-Fi or mobile data**.

## How to record the numbers

**Performance Stats (FPS, memory, CPU, GPU):**
1. In the game, tap the **Roblox icon** at the top left, open **Settings**, and turn on **Performance Stats**. A bar appears at the top showing:
   - **Mem** (memory in MB);
   - **CPU** and **GPU** (milliseconds per frame);
   - **Ping** (ms) and network.
2. **FPS:** if the bar shows FPS, use it. If not, work it out as **1000 ÷ the larger of CPU and GPU**. For example, CPU 30 ms and GPU 25 ms gives 1000 ÷ 30 ≈ 33 FPS.
3. Tapping a stat opens its graph. Orange or red bars are slow frames. Note whether they're brief, or constant for 10 seconds or more.

**Memory, cross-check:** type `/console` in the chat to open the Developer Console, then the **Memory** tab, and note the total at the top. Use this if the bar has no memory figure.

**Loading time** (use a stopwatch):
1. Fully close the Roblox app first.
2. Start the stopwatch when you tap **Play**. Note the time when **you can walk** (the thumbstick moves you), then when **your furniture is in the studio**.
3. Do it twice: the first join (cold), then leave and join again at once (warm).

**At each route stop:** stand still, look around slowly for 10 seconds, then write down Mem, CPU, GPU, FPS and Ping.

**Recording sheet** (copy it into your notes):

| Stop | Mem (MB) | CPU (ms) | GPU (ms) | FPS | Ping | Orange bars? |
|---|---|---|---|---|---|---|
| 1 Inside your studio | | | | | | |
| 2 Outside Maplewood Apartments | | | | | | |
| 3 Oak Lane (looking north at the tree line) | | | | | | |
| 4 Birch Court | | | | | | |
| 5 Main Street, in front of the shops | | | | | | |
| 6 Maplewood Park, by the fountain | | | | | | |
| 7 The Community Center | | | | | | |
| 8 Riding the bike: a lap of Main St and Maple Ave | | | | | | |
| 9 After 15 minutes of play, back at stop 5 | | | | | | |

Also note: phone model; Wi-Fi or data; loading cold and warm (walk / furniture).

## Session 1: you, on your phone (about 60 minutes)

| # | Do this | Expected | Rows |
|---|---|---|---|
| 1 | Measure **loading** cold and warm, as described above. | You can walk soon after the world appears. Your furniture is there when you arrive, not 15–30 s later. | **O2 (blocker)**, O19 |
| 2 | Walk the **route**, stops 1 to 8, filling in the sheet. Note anything that pops in or disappears, especially trees and the city skyline. Look at the north tree line from Oak Lane, the park and the air. | Steady and playable, ideally 30 FPS or better. Nothing pops in; the skyline is always there; the tree line looks full and natural. | **O2, P2 (blocker)**, P3, P8 |
| 3 | **Moving:** walk, run, jump, turn quickly and stop suddenly, on grass, pavement and the apartment stairs. Then ride the bike up and down Main St, turning and stopping. | Moves the moment you touch the thumbstick and stops when you let go. No rubber-banding (being pulled back), stutter or sliding. The bike is the same, at bike speed. | **O3 (blocker)** |
| 4 | **Full-screen phone:** open it while walking, then while riding. Try the thumbstick and jump button. Close it. | With the phone up, the thumbstick and jump button are gone and nothing moves (the bike rolls to a stop). Both come back when you close it. | **O4 (blocker)** |
| 5 | **Work and the town:** do a job with a tool (mowing, raking or the hose), then a dog walk. Then stand on Main St for a minute. | Tools look and move as before; the work counts; the dog follows. Walkers and residents walk normally; cars drive and stop at the junctions. | **O5 (blocker)** |
| 6 | **Quick confirmations** while you're there, each a minute or less: | | |
| 6a | Ride the bike to a mowing job and to a dog walk. | You ride there, and you're off the bike at the lawn or the dog. | O10 |
| 6b | Take Miss Reed's apartment job. | "2B · upstairs, back stairs"; the trail leads to 2B's door. | O12 |
| 6c | In Threads, try on the Leather Jacket over your own avatar, then leave the fitting. | The whole top shows, arms included; your own clothes come back. | O13 |
| 6d | Read the "New in Maplewood" card, then turn the phone sideways. | Text clear of the Open buttons; the card fits after turning. | O14 |
| 6e | Look at the basket or rack on your bike, parked and riding. | Sits right on the bike, over the wheel, and moves with it. | O16 |
| 6f | Look into the shops from Main St; do a Floor Sweeping job. | No leaves inside the shops; shops lit; dust easy to see. | O17 |
| 6g | Do a single Grocery delivery on the bike. | You ride to the counter and on to the door. The bag rides in the basket (or in your hand without one). Get off at the door to hand it over. | O18 |
| 6h | Take jobs from inside the apartment, a shop and outside. | The yellow trail appears each time. | O20 |
| 6i | Look at a few trees up close. | They look as before, with shadows. | P1 |
| 6j | Take a delivery far from where you are and ride. | The trail is redrawn as you go; the job pin stays. | P4 |
| 6k | Lower the phone, earn some cash (finish a job), raise the phone. | The open app shows the new amount. | P6 |
| 7 | **Server shutdown**, see the steps below. | Paid once, and no "save opened on another server" message. | O8 |
| 8 | **Rejoin check** (straight after step 7). | Everything kept, including Preferred Work. | O9 |

### Step 7: server shutdown during a delivery route (about 10 minutes)

**Full form** (Level 5, bike and basket or rack):
1. In the Grind Line app, set **Preferred work** to a skill, for example Animal Care. The card is under the duty switch. This is for step 8.
2. Open **Bank** and write down your **balance**.
3. Accept a **delivery route** (Maple Market, Threads or Hartwell) with 2 or more packages. Load it and deliver **exactly one** package, not all. Write down the pay shown.
4. On the PC, go to **create.roblox.com** and open **Creations**. On **[TESTING] The Grind Line**, open the **⋯** menu and choose **Shut Down All Servers**, or **Restart Servers for Updates** if that's the one offered. The same option is also in the **⋯** menu on the game's page on roblox.com.
5. On the phone, you're disconnected. Note the exact message you see.

**Expected:** you do **not** see "Your save was opened on another server".

**Short form** (if your save can't do a delivery route): do steps 1, 2, 4 and 5 without the route. It still checks the shutdown message and that your save survives.

### Step 8: rejoin check

1. Rejoin the game.
2. Open **Bank**. **Expected:** the balance is your step 7 balance plus the one package's pay, **paid once**. There's one payment such as "Job: … (1 of N)", and packages delivered went up by one.
3. Check that cash, level, stars, the bike and its basket, Fitness and your purchases are as before.
4. Open the Grind Line app. **Expected:** Preferred work is still the skill you chose, and over the next few calls about half are that kind of work, when your level allows.

## Session 2: two devices, same server (about 30 minutes)

Join the [TESTING] game on the PC first, then have the second device join **your** server, from your profile or the friends list.

| # | Do this | Expected | Rows |
|---|---|---|---|
| 1 | Walk around each other, then side by side down Main St, then one follows the other closely. Each watches the other. | The other player moves smoothly on your screen: no jumping, freezing or sliding. | **O6 (blocker)** |
| 2 | One rides the bike past the other, then both ride together. | Smooth on both screens. The rider is seated on the saddle, hands on the grips, feet on the pedals, with the right foot down when stopped. | **O6, O15 (blocker)** |
| 3 | Both take jobs at the same time, at different houses, one with a tool. | Both work normally; each sees the other working and their tool moving. | **O6 (blocker)** |
| 4 | The second player looks at their own furniture just after joining. | Their own furniture is there at once. Neither player sees pieces they don't own. | O19 |
| 5 | One walks a dog far away (across town), then comes back to the other. | When they're back in view, the dog walks with them again. | P5 |
| 6 | Both try to take a job at the **same** house. Then one leaves the game mid-job. | Only one gets it. After leaving, the house is free again; each player is paid once for their own work. | 3.3, 4.7 |
| 7 | Anything at all that feels slower, laggier or different from before. | Nothing. Write down anything. | — |

## C. Optional: streaming comparison (about 25 minutes)

**Not a blocker.** Today almost everything is within about 1,100 studs of the town centre, so the two builds should measure about the same. Claude will ask for this again once Westbridge's greybox is in the place, when it matters. If you want to run it now:

1. **Build A** is the published version 509. Its route numbers come from Session 1, step 2.
2. **Make build B:**
   1. Open the place in Studio.
   2. In the Explorer, click **Workspace**. In Properties, find **StreamingTargetRadius** and change **3000** to **1024**. Leave **StreamingMinRadius** at **512** and touch nothing else.
   3. Choose **File → Publish to Roblox**.
3. **Measure build B** on the same phone, under the same conditions (Do Not Disturb, same network): loading cold and warm, then route stops 1 to 9. Use a second sheet labelled "B".
4. **Put A back:**
   1. In Studio, set **StreamingTargetRadius** back to **3000**.
   2. Choose **File → Publish to Roblox**.
   3. Tell Claude, who checks that the place reads 512 / 3,000 again.
5. **Compare:** memory is the number to watch. If B is clearly lower, about 100 MB or more, with no popping, a smaller target suits phones. Claude will recommend a value with the numbers; nothing changes without your approval.

## Sending the results

Send Claude:
- your notes and both recording sheets;
- the phone model, and Wi-Fi or data;
- the loading times;
- the step 7 message and Bank figures;
- any screenshots.

Claude marks each row in MASTER_TEST_CHECKLIST.md, only from what you report, and tells you whether B1–B3 passed.
