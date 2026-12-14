# Player testing guide: two players, the published game, a phone and real pacing

Added 2026-12-12 (Phase 7.6). Everything here needs real people, real devices or the published game,
so Claude can't do it in Studio. Everything Claude could check in Studio has been done and isn't
repeated here (see [MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md), "Outstanding").

**Time:** about 2½ hours in four sessions, which you can do on different days. Session 4 (pacing)
can be your son playing alone.

## Before you start

- **Publish the current version privately** (File → Publish to Roblox). Keep the game private, or
  open to friends only. Only you can publish.
- **You need:**
  - **Player A:** your account, on a PC.
  - **Player B:** your son's account, on a **phone** (the main phone check). A tablet as well is a
    bonus.
- Both join the **same server**: A joins first, then B joins A through the friends list ("Join").
- The Studio dev panel doesn't exist in the published game, so everything here is ordinary play.
  Player A will need money and levels from normal play: use an account that has played before.
- **Write down anything odd**, with the time and what you were doing. A phone screenshot helps.
  Send the notes to Claude afterwards. Nothing gets marked as passed unless you saw it.

## Session 1: two players together (about 50 minutes)

| # | Do this | Expected |
|---|---|---|
| 1.1 | Both go home to your own studio (Maplewood Apartments) and look around. A buys a piece of furniture. | Each sees only their own furniture. B's studio doesn't change when A buys. You can walk through the other player's furniture. |
| 1.2 | A puts on a Threads outfit (a hat, a top and runners). B looks at A. Then B does the same and A looks. | Each sees the other's clothing. Each Wardrobe and Bank shows only their own purchases. |
| 1.3 | A uses "Try on" for a piece A doesn't own. | B may see it on A, but it isn't bought: A's Bank is unchanged. |
| 1.4 | Both open Messages, Skills and Achievements. | Each sees only their own messages, figures and achievements. |
| 1.5 | If either reaches Level 10 during the test, check the other. | Only the player who reached 10 gets the card, the cap, the achievement and Mr. Collins's message. |
| 1.6 | Both take bikes out of the Garage and ride past each other. A tries to sit on B's bike. | Each rides their own. A can't use B's bike. Riding past each other doesn't knock anyone over. |
| 1.7 | B leaves the game while riding. A watches B's bike. | B's bike disappears with B. |
| 1.8 | Both take jobs at the same time at different houses, then both at the same shop (for example two Threads or grocery deliveries). | Both jobs work. A house in use by one isn't given to the other. Shared pickup counters work for both. |
| 1.9 | While B is on a job, B leaves the game. A takes jobs for a few minutes. | B's house becomes available again (A can be sent there). |
| 1.10 | Check both Banks after the jobs. | Each job paid once, to the right player. |
| 1.11 | At the hour's Running Club (reminder at :55), both join at the fountain and run. Partway round, B leaves the run (walks away or leaves the game). | A finishes normally and gets the run's rewards. B gets nothing for an unfinished run. Nobody else is affected. |

**Delivery routes (Milestone 7A, added 2026-12-13).** Both players need level 5 or more, a bike
with a Front Cargo Basket, and two single deliveries finished for the same shop (a route is
offered after that).

| # | Do this | Expected |
|---|---|---|
| 1.12 | Both take a route from the **same shop** at the same time (for example two Threads Routes). Both collect at the counter. | Both are given their own packages at the same counter. Each bike shows only its own packages, and each player sees the other's. |
| 1.13 | A rides to one of B's doors and gets off there. | A can't hand over B's package. Only the owner's door on the owner's route counts. |
| 1.14 | Both do some other job at a house that's on the other's route. | Neither job is refused or blocked: routes never reserve a house. |
| 1.15 | B leaves the game partway through a route, after delivering one package. A takes jobs for a few minutes. | B's route slot at the shop comes free. A is still offered routes and singles from that shop. |
| 1.16 | Check both Banks. | Each finished route paid once, to the right player. |

## Session 2: leaving and rejoining (about 15 minutes)

**Before leaving**, Player A notes or photographs:
- the HUD: cash, level, XP bar, stars;
- Bank (the last few entries) and Skills (Overview and My Skills);
- Community (Fitness and achievements) and Inventory (owned and selected equipment);
- the Garage (bike owned);
- Home (what's placed), Wardrobe (owned, worn, and "Hide my hair under hats");
- Messages (which are unread).

Then leave the game, wait one minute, and rejoin.

| # | Check after rejoining | Expected |
|---|---|---|
| 2.1 | All of the above | Exactly the same. Nothing missing, nothing doubled, cash not changed. |
| 2.2 | Outfit and hair setting | Your outfit and hair choice come back on their own, about 8 s after loading. |
| 2.3 | Messages | Same list and same read/unread state. No introduction or shop news arrives a second time. |
| 2.4 | A player who has reached Level 10 | The cap, the Maplewood Professional achievement and Mr. Collins's message are each there once. The Level 10 card does **not** show again. |
| 2.5 | **The card coming back:** reach a new level, and leave **without** pressing Continue on the card. Rejoin. | The card shows once on rejoining. Press Continue, rejoin again, and it doesn't come back. |
| 2.6 | Rejoin a third time | Still nothing doubled (cap, message, achievement, purchases). |
| 2.7 | **Cargo kept:** before leaving, note what's fitted to the bike in the Garage (basket, rack and panniers). | The same cargo is owned and fitted after rejoining. Nothing is charged again. |
| 2.8 | **Partial route:** take a route of 3, deliver one package, then leave the game in the middle of the next stop. Rejoin. | The Bank shows one line, "Job: … Route (1 of 3)", with that package's share. No tip, no XP. It is not paid a second time on the next rejoin. Stars unchanged. |
| 2.9 | **Packages delivered:** open Skills → Career after a few routes, leave, rejoin. | The "Packages delivered" figure is the same as before leaving. |

## Session 3: the phone (about 50 minutes, Player B's phone)

**R. First of all: the in-game phone upright and sideways (Milestone 7B, about 15 minutes).** Do
this on an Android phone and on an iPhone if you can. Report anything odd before anything else,
because the "Rotate to portrait" default depends on it.
1. **Rotation lock off** (the phone's own setting). Hold the phone sideways and tap the green phone
   button. The game should turn upright and the in-game phone fill the screen. Close it with the
   ✕ at the top right: the game turns sideways again. Note whether the turn felt quick and whether
   anything flickered or jumped.
2. **Rotation lock on.** Open the in-game phone again. Note what happens: it probably stays
   sideways. Tap **🔍 Bigger phone** (bottom left of the in-game phone): you should get a big
   sideways phone you can read without squinting.
3. In the big sideways phone, tap **Smaller** to go back, and **🔄 Rotate: Off** then **On** to
   switch the setting. With Rotate off, opening never turns the game upright.
4. **Movement:** while the in-game phone fills the screen, try the thumbstick and the jump button.
   The character shouldn't move, and the camera shouldn't spin. Try it on the bike too: the bike
   stops without getting off. Close the phone: you can move again.
5. **Reading:** open every app upright, then in the big sideways phone: Grind Line, Bank, Maps,
   Contacts, Shopping, Inventory, Home, Community, Messages, Garage, Skills. Is the text
   comfortable at arm's length? Is anything cut off? Are buttons easy to hit? Do lists scroll?
6. **Turning mid-use:** open Shopping, scroll halfway down, and turn the phone. You should be on the
   same screen at about the same place.
7. **Calls:** wait for a call while holding the phone sideways, then another while the in-game phone
   is upright. The game should never turn by itself for a call. Answer one and decline one; both
   should be easy to reach.
8. **Timed job:** accept a job, open the in-game phone upright, turn it a few times, close it. The
   job's timer should keep running normally (it never pauses or restarts).
9. **Leaving and rejoining:** set Rotate off and Bigger phone on, leave, rejoin. Both should still be
   set.

**Measuring:**
- Turn on **Performance Stats** (Roblox menu → Settings → Performance Stats). It shows frame rate
  (FPS) and memory.
- Write the numbers down at each stop. If the menu has no such option, open the developer console
  by typing `/console` in chat (Memory tab) and note the total.

**A. Loading:** time from tapping Play to being able to move (use a stopwatch). Also note how long
until furniture and clothing appear.

**B. The performance route** (walk or ride; at each stop look around for 10 seconds, then note FPS
and memory):
1. Maplewood Apartments (inside your studio, then outside)
2. Oak Lane
3. Birch Court
4. Main Street (in front of the shops)
5. Maplewood Park (by the fountain)
6. the Community Center

**C. Using the game on a phone** (tick what's fine, note what isn't):
- Phone: opens quickly; apps respond to taps; text readable without zooming; lists scroll.
- A job: accept a call, follow the arrow, do the work with the tools (mowing, washing, carrying),
  get paid.
- Equipment: choose a tool in Inventory; it's used on the next job.
- Bike: take it out, ride (steering and pedaling), park it.
- Running Club: join, run, finish.
- A delivery route (level 5 or more, basket fitted): accept the call, collect at the counter, get on
  the bike to load, follow the arrow, get off at each door and hand over. The "Stop 1 of 3" line
  on the job card is readable. Note the FPS while riding with the packages on the bike.
- The Garage's cargo section: fit and remove the basket.
- Shopping: browse each tab, open a product, buy one cheap thing.
- Home: place and swap a piece.
- Wardrobe: wear and remove a piece; the hair switch.
- Messages: open a conversation; use one button (for example Directions).
- Skills: switch tabs, open a skill.
- A level-up card (any level): readable, scrolls, Continue easy to tap.
- The Level 10 card, if B reaches it: fits, scrolls, the Open buttons and Continue work.

**Target:** steady and playable, ideally **30 FPS or better**. Don't change graphics settings to get
there. Just note the device model and what you saw.

## Session 4: real pacing (as long as it takes to reach Level 10, or 60 minutes)

Use an account that has **never played** The Grind Line (a fresh save). Play normally; don't rush
and don't wait around. Keep a simple log (pen and paper is fine):

| When | Write down |
|---|---|
| Start | The time you pressed Play |
| First call | Minutes until the first job call |
| First job finished | Minutes, and pay plus tip |
| Each new level | Minutes, level, cash, how many jobs so far |
| Each purchase | Minutes, what, price |
| The bicycle | When bought (if bought) |
| Delivery routes (Milestone 7A) | Each route: which one, how many packages, minutes from accepting to being paid, pay plus tip |
| Level 10 (or stop) | Minutes, cash, total tips, jobs done; Skills app total XP |

Afterwards, a rough guess of how much time went on travelling, on jobs, and on waiting for calls.

**Ideally three players**, each with their own fresh account:
- **career-focused:** tools and the bike first;
- **balanced:** a mix;
- **lifestyle-focused:** clothes and furniture first, still working.

One is enough if that's all there's time for. Claude compares it with the pacing model (about
81 minutes to Level 10 at full Standard job length) and suggests any changes separately, for
approval.

## Session 5: Milestone 8, social and community (about 40 minutes, two accounts)

Do your Creator Hub steps first (MILESTONE_8_PLAN.md, "Your Creator Hub steps"). A and B join the
same server, as in session 1. Steps 5.6 and 5.7 need a second server: B joins the game on its own
(not through A) after A's server is full, or ask a friend in another server to look.

| # | Do this | Expected |
|---|---|---|
| 5.1 | Both open Contacts → People and look at each other's profile. | Level, title, career and community figures. No cash or Bank. Earnings only once that player turns on "Show career earnings". |
| 5.2 | B sets "Who can invite me" to Friends only. A invites B to the next Running Club (from the profile, within 5 minutes of it). | If A and B are Roblox friends the card arrives; if not, A sees "Not this time". |
| 5.3 | A taps "Invite friends to play". | Roblox's own invite screen opens. |
| 5.4 | A blocks B (Roblox menu → B → Block), then both look at People. | Neither sees the other; neither can invite the other. Unblock afterwards. |
| 5.5 | Both leave and rejoin. | The two settings and the community counts are as you left them. |
| 5.6 | Both finish a job or two, then press Tab and look at the Friends and Global tabs. | Professional XP is listed for both. |
| 5.7 | Look at the Community Board in the Community Center lobby and at Community → Events → "Community Board · this week", in two servers. | The same top 10 within 5 minutes. A player who left stays on it. Your own count matches your jobs this week. |
| 5.8 | After Monday 00:00 UTC (Sunday evening in the US), join again. | The board starts again, your count is 0, last week's top 3 are named at the foot, and your lifetime figures (Skills, Achievements) haven't changed. |

## Session 6: Milestone 9, professional development (as long as it takes, one account, your phone)

Play normally; don't use the Studio dev panel (it isn't in the published game). A course needs a
skill at level 3 (500 skill XP) and a certificate needs level 5 (1,750), so this runs across
several play sessions. Landscaping jobs (Gardening, Lawn Mowing) get there fastest.

| # | Do this | Expected |
|---|---|---|
| 6.1 | Open Skills → My Skills. Finish a job and look again. | Each skill has a level pill and a bar to the next level. A level-up shows a toast. |
| 6.2 | Once a skill is level 3, go to the Community Center's north wing and press E at the Training Center desk. Start that skill's course. | The sheet fits on your phone screen. "Course started" toast. |
| 6.3 | Do a job in a different skill, then leave the game and rejoin. | The other job doesn't count. Skills → Career still shows the course and its count after rejoining. |
| 6.4 | Finish three jobs in the skill at 85% or better. | "1 of 3", "2 of 3", then "Course complete: you're trained in …". |
| 6.5 | Read Skills → Career → "Your next steps". | Suggestions that match what you've actually been doing. Every job stays open. |
| 6.6 | Once the skill is level 5 with at least 5 rated jobs averaging 90% or better, press E at the Certification Office desk (south wing) and get certified. | "You're now a Certified …". Your name on the wall. The certificate on My Skills, Career and your profile. |
| 6.7 | Leave and rejoin. | Levels, the course and the certificate are all still there; your name is back on the wall. |
| 6.8 | With a second account (or a friend) also certified, each looks at the Certification Office wall on their own screen. | Both names, newest first, on both screens. |

## Session 7: Milestone 10, economy and retention (one account over a week, your phone; two accounts for 7.6)

Play normally. Everything here is optional to the player, so check that it never feels like a chore.

| # | Do this | Expected |
|---|---|---|
| 7.1 | Open Skills → My Skills. | "Today's featured skill" card: the skill, +25% skill XP, the hours left. Readable on your phone. |
| 7.2 | Finish a job in the featured skill. | Its skill XP is a quarter higher than usual. Pay and XP are unchanged. |
| 7.3 | Come back after midnight UTC. | The next skill is featured. Nothing was lost for missing a day. |
| 7.4 | Start a course at the Training Center, then go on duty for 10 minutes. | About half the calls are in the course's skill. Other work still rings, and it doesn't feel forced. |
| 7.5 | Open Community → Events and scroll to "Weekly goals · optional". Play toward the three goals over the week, leaving and rejoining in between. | Progress is kept between sessions. Each goal finished shows a toast. All three give a free gift in your things (never put on for you) and "1 week completed". The card and the profile emblem are readable on your phone. |
| 7.6 | With a second account in the same server, both look at their weekly goals and featured skill. | The same goals and featured skill for both, but each has their own progress. One player's job doesn't count for the other. A community event counts for everyone who finished it. |
| 7.7 | On Monday (00:00 UTC), open the card again. | New goals. The weeks completed and the gifts are still there. An unfinished week cost nothing. |
| 7.8 | After a day or two of play, open Creator Hub → your game → Analytics. | The economy events (Cash, Gameplay and Shop), the `Levels` funnel, onboarding and the custom events (JobSeconds, CallAnswer and the rest) appear. |

## Session 8: Milestone 11, Server Authority in the published game (about 60 minutes)

> **Replaced 2026-12-14** by [MILESTONE_11_FINAL_TESTING.md](MILESTONE_11_FINAL_TESTING.md): the
> same checks for version 509 (already published), in two sessions, with exact measuring steps.
> Use that guide; this section is kept for the record.

Added 2026-12-13. **First publish** version 484 (File → Publish to Roblox): it has Server
Authority on, with the whole map kept loaded. The game stays private. You need your account
on a PC and your son's on a phone, in the same server, as in Session 1. Part A is one account,
your phone.

**A. On your phone, alone (about 25 minutes)**

| # | Do this | Expected |
|---|---|---|
| 8.1 | Join on your phone. Time from tapping Play to being able to move. Then walk the performance route from Session 3 (B: apartments, Oak Ln, Birch Ct, Main St, park, Community Center), noting FPS and memory at each stop (Performance Stats, or `/console` → Memory). Note the phone model. | Steady and playable, ideally 30 FPS or better. These numbers are the baseline for Server Authority. |
| 8.2 | Walk, run, jump, turn quickly, stop suddenly, on grass, pavement and stairs (the apartment steps). | Moves the moment you touch the thumbstick and stops when you let go. No rubber-banding (being pulled back), stutter or sliding. |
| 8.3 | Ride the bike up and down Main St, turning and stopping. | The same: immediate, smooth, at bike speed. |
| 8.4 | Open the full-screen phone while walking, then while riding. Try the thumbstick and jump button. Close it. | With the phone up, the thumbstick and jump button are gone and nothing moves (the bike rolls to a stop). They come back on close. |
| 8.5 | Do a job with a tool (mowing, raking or the hose) and a dog walk. | Tools look and move as before; work counts; the dog follows. |
| 8.6 | Stand on Main St for a minute. | Walkers and residents walk normally, cars drive and stop at the junctions. |
| 8.7 | In the Grind Line app, set Preferred Work to a skill (say Animal Care). Leave, rejoin. | Still set to that skill. About half of calls are that kind of work (when your level allows). |

**B. Shutdown during a delivery route (about 10 minutes, any device)**

You need the bike with a basket or rack (a delivery route carries 2 or more packages).

| # | Do this | Expected |
|---|---|---|
| 8.8 | Accept a delivery route (Maple Market, Threads or Hartwell) and deliver **one** package, not all. Note your bank balance just before. | — |
| 8.9 | On a PC: Creator Hub → The Grind Line ([TESTING]) → the ⋯ menu → **Shut Down All Servers** (or **Restart Servers for Updates** if that's the one offered). You're disconnected. | You **don't** see "Your save was opened on another server". |
| 8.10 | Rejoin. Open Bank. | A payment "Job: … (1 of N)" for the package delivered, paid once. Packages delivered went up by one. |

**C. Two players (about 25 minutes, PC and phone, same server)**

| # | Do this | Expected |
|---|---|---|
| 8.11 | Walk around each other, then side by side down Main St, then one follows the other closely. Each watches the other. | The other player moves smoothly on your screen: no jumping, freezing or sliding. |
| 8.12 | One rides the bike past the other, then both ride together. | Smooth on both screens; seated and pedalling. |
| 8.13 | Both take jobs at the same time (different houses), including one with a tool. | Both work normally; each sees the other working and their tool moving. |
| 8.14 | Join a Running Club run together if one is on (or skip). | Both can follow the route and finish. |
| 8.15 | Anything at all that feels slower, laggier or different from before. | Nothing. Write down anything. |

**Afterwards:** send Claude your notes and the numbers. If Server Authority passes, Claude
recommends keeping it on, and then prepares a second build with streaming at a normal radius,
so you can walk the same route on the same phone (8.1) and compare.

## Sending the results

Send Claude the session notes, the FPS and memory numbers with the phone model, the pacing log,
and any screenshots. Claude marks each check in MASTER_TEST_CHECKLIST.md, but only from what you
report.
