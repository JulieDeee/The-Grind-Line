# Condo buying: from what's on main to open at Level 16 (Residential Development, 2026-12-31)

**Status: agreed with Gameplay, Department 12 and Interior Design (2026-12-31). Turn 1 is in the live version, switched off. Julie approved A2's inside and twelve places to decorate
on 2027-01-01 ([APPROVALS_2027-01-01.md](APPROVALS_2027-01-01.md), 23). Opening is still its own yes.**
The rules are in [HOME_BUYING_PLAN.md](HOME_BUYING_PLAN.md) and the pages in [HOME_BUYING_PAGES.md](../gameplay/HOME_BUYING_PAGES.md);
Julie approved both on 2026-12-27. This page says what's left, in which order, and who does it.

**In short**
- **Julie can walk the first condo now.** It's in the live version (170), for the owner and listed testers. Nothing has to be built for that visit.
- **The server part, the pages and a bought home's inside can go into Studio switched off, before Julie's yes.** All 22 scripts where Studio has its own copy are
  explained: main's are Studio's plus home buying's own changes, so no live fix is lost.
- **Four pieces are still to be built before a player can really use a condo** (section 3). Residential's part of Turn 3 is ready on main,
  switched off and not tried in Studio: the owner's doors, the twelve places, and where a player stands. A bought home's inside is on main too.
- **Condos can open with "keep both" only.** Trade-in can come later without changing the saves, with one small number worth saving from day one (section 6).

**The gates, none of which this page moves**
- No address goes on sale, and homes don't open, before Julie has approved the first condo's inside.
- Nothing opens before Level 16 is open (`Levels.LEVEL_16`, off; [LEVEL_16_PLAN.md](../gameplay/LEVEL_16_PLAN.md)). A test fails if the homes' switch is on while the game's top level is under 16.
- Nothing is uploaded without Julie's yes for that item. Julie sees Mr. Lockwood's and Ms. Costa's 3D looks first.

## 1. The first condo's inside (A2)

### Julie's way in

On the live version, with the phone account that's a tester:
1. Go to **Linden Court Apartments** in Westbridge.
2. At the glass entrance, tap **Open**.
3. Go up to the **2nd floor**. At the condo door that shows a button, tap **Open**. That's Condo A2.
4. Look around. The **Look** button in the top corner changes the style. **Keep it plain** is what a buyer gets.
5. The balcony door has an **Open** button too.

Nothing is saved or paid. No button at a door? Wait a moment and step closer.

**Two things to tell us afterwards:**
- Is the condo finished, the silver kitchen included?
- Which places should hold decorations and furniture? Our twelve suggestions are in section 7, number 2.

(For us: the button says "Test entry". A change of look can take about three seconds the first time. If no button comes at all, `/console` prints one line that says why.)

### What's there
The whole flat, live for testers: kitchen A, the bathroom with the towel rail and mirror edge, laundry closet, bedroom, smooth walls, floors,
lights, blinds, door handles in the rooms' metal, and a balcony door that opens. It can be seen plain and in the three looks, each furnished.

### What's missing before it can be called finished
**Settled on 2027-01-01:** 1, 2 and 3 below. All twelve places are in the room list (Config/HomePlans, on main, not in Studio). What Julie was asked:

| # | What | Where it stands |
|---|---|---|
| 1 | **The condo as a whole** | Never judged in person. Julie: "i will have to see it in person" (2026-12-27) |
| 2 | **The kitchen's silver in place** | Its color changed after the picture Julie approved (Metal reads brass on phones). Later changes, chrome and gold, were approved from pictures |
| 3 | **The decorating places** | Six are proposed: five pictures and the top of the chest. Twelve more ideas with pieces the shop sells are in [FLAT_A_MORE_PLACES.md](FLAT_A_MORE_PLACES.md). **Today 31 of the shop's 46 home pieces have no place in A2** (Department 12): every rug, armchair, bookshelf, floor lamp and coffee table, and all decorations. With the six and our suggested 1, 2, 3, 4, 8 and 12, only the coffee tables are left out, and the small table pieces until the chest is on sale |
| 4 | **Four new pieces:** wardrobe, chest of drawers, dressing table, table for four | One sample of each stands there. They aren't on sale and have no approved price |

- **The chest's top is in the list, but takes nothing yet:** the chest isn't on sale, and Gameplay's layouts can't stand a piece on another one.
- **4 can wait.** A place shows on the phone only once a piece for it is on sale. A condo has nine: sofa, TV, dining table, armchair, bookshelf, floor lamp, rug, bed, side table. And seven for pictures.
- **For Julie to know on the visit:** the wardrobe, chest, dressing table and table look the same in all three looks, because only the first
  look's were made. The switch shows the silver metal only.

**The yes to ask for is about all four condos in block A.** A2 and A4 are the same; A3 and A5 are the mirror image. The mirror has never been looked at
in Studio, so Interior Design takes a picture of A3 in Turn 2 and it goes with the question or right after it.

## 2. The Studio turns

Every turn starts when Executive Development names it, claims the "IN STUDIO NOW" line, and ends with the switch **off** in Edit.

| Turn | What | Who | Needs first | Players see |
|---|---|---|---|---|
| **1** | All of main's home buying, switched off, a bought home's inside included: 22 changed scripts, 11 new | Gameplay, with Department 12 and Interior Design | The coming save | Nothing new |
| **2** | A bought home's inside looked at with the switch on **in Play only,** and A3's picture. Fixes, if it needs any | Interior Design | Turn 1 | Nothing new |
| **3** | The owner's doors, visiting a home for sale, the two desks, starting the game at home, keeping other households out of sight | Residential, Gameplay, Interior Design | Turn 2 | Nothing new |
| **4** | Mr. Lockwood and Ms. Costa sitting at their desks | World | Julie's yes to their looks, and to uploading their color maps | Two people at Lakewalk Realty |
| **5** | The whole path with the switch on **in Play only**, then QA (section 4) | Gameplay, Department 12, then QA | Turns 1 to 3 | Nothing new |
| **6** | The switch, with Level 16's | Gameplay | Julie's yes to the condo, Level 16's jobs, QA's pass | Condos open |

- **Julie's walk through A2 doesn't wait for Turn 1.** It uses the testers' visit, which is live already.
- **Turn 1 is the first Studio turn after the coming save, before Restaurant Row** (Executive Development, 2026-12-31). It then gets a save of its own, switched off.
  Turns 2 and 3 follow as they're ready; Turn 5 comes with Level 16's.
- **Why it shouldn't wait longer:** every week Studio and main differ in these scripts, each live fix has to be
  made twice.
- **Turn 1 should be saved, published and played switched off at least one version before Turn 6.** It replaces the code behind the studio's furniture and the shop, so
  any trouble shows while no one can own a condo yet. It also means the version before the opening already knows what a home is.
- **Turn 4 can go anywhere after Julie's yes.** The desks' buttons work without the figures, as Mr. Langford's does.

### Turn 1: how each script gets from Studio's copy to main's

**The turn's list is Department 12's:** [HOME_BUYING_PAGES.md](../gameplay/HOME_BUYING_PAGES.md), section 5. It has every script with
its figures in Studio and on main, the order, what to play, and the way back.

**The rule: main's whole file goes in, never a patch.** That is safe because main already has every live fix. Department 12 and Residential checked it separately on 2026-12-31, without
opening Studio, and came to the same figures:
- every line that only Studio's copies have is one home buying replaces;
- main has three other changes since. Level 16's code is in Levels and AchievementLogic, switched off. And in PhoneController, a $1,000 total fits on the smallest phone's call card. It goes in with this turn or Level 16's, whichever is first (section 5);
- of the 18 copies without home buying, 15 match what the save notes recorded. The other three (HomeController, V5Start, PlayerDataService) aren't recorded, only named as version 145's;
- the 19th, Phone.ShopView, joined on 2026-12-31 with Shopping's words (Department 12's figures). The three interior scripts joined the same day, when
  a bought home's inside went on main (Interior Design's figures).

**What this page adds to that list**
1. **All 22 are read in Studio before anything is written.** If one differs, stop: somebody made a live fix since. It goes to main first, then the turn starts from the new figures.
2. **All in one go in Edit, with no Play in between:** HomeService and HomeLayout alone would break homes.
3. **Already in Studio and only read:** HomePlans (both copies), CallService, Phone.CallPage, Phone.Kit, Interiors and InteriorDraw.
4. **ShopApps, Phone.ShopView, the three interior scripts and InteriorService stay out of every save until this turn** (Executive Development). Main's `Server` (init) starts InteriorService,
   so the inside can't be left for a later turn. Shopping's new words wait for Julie's yes, but no longer decide whether the two go in.
5. **The switched-off Play also covers the studio's furniture,** on an older save with pieces standing: buy one, try one, put one away, Restore. The code behind it is new.
6. **Afterwards** the "NOT main's until home buying" list in the save notes goes away.

**Until Turn 1, a live fix to one of the 22** starts from Studio's copy and goes to main in the same commit, with both its new figures in section 5's table. Executive Development
is told first, and for PhoneController Transportation & Logistics too.

## 3. What isn't in yet

**Already done, though the queue still lists it as open:** the metal finishes' three changes in HomeSave. They're on main (9d80cb9d, with tests): what was bought is
kept when a room is painted, a look keeps the metal, and "Metal" is its own paid step. They go in with Turn 1.

**Needed before condos open:**

| | What | Who | State today |
|---|---|---|---|
| **A** | **A bought home's own inside,** and trying a color on the real walls | Interior Design | **On main since 2026-12-31** (0e591d1e), switched off. It goes into Studio with Turn 1; nobody has seen it there with the switch on. Without it a bought condo has furniture, but no kitchen or bathroom |
| **B** | **The owner's doors:** the building's glass entrance, the front door, the balcony door | Residential | **Built on disk, switched off** (`HomeDoors`, 2026-12-31), for condos, their visitors included. Tested on copies of the doors, **not in Studio.** The balcony's way of opening has Executive Development's yes, for condos only (HOME_BUYING_PLAN.md, section 3). What's left is below |
| **C** | **Looking round a home for sale:** Visit, See another, Leave | Gameplay the visit, Residential the door, Interior Design the plain rooms | **Not built.** The phone's part is built and on main, the walk included; the Visit button hides until Gameplay's part is linked. The rooms' models go only to owners today, so a visitor needs them too: Interior Design adds that (below) |
| **D** | **Mr. Lockwood's desk and Ms. Costa's:** a Talk button at each, and the gold trail there | Gameplay | The rooms and desks stand in Studio. **The buttons aren't built,** and the phone's **Call Mr. Lockwood** hides until `desk()` gives his place. Mr. Langford's (`PropertyService`, `Properties.DESK`) is the pattern; the phone's `OpenHome` is ready for both |
| **E** | **Starting the game in the home they live in** | Gameplay, with Residential's place to stand | **Not built.** Everybody starts at the studio's one starting point. Approved on 2026-12-27 (question 5) |
| **F** | **Another owner of the same condo isn't seen inside** | Interior Design with Gameplay | **Half built.** Each screen draws only its own player's home, so another owner's rooms never show. Hiding the other household's **people** isn't built (below). Approved with choice A. It matters as soon as two people can own homes in one server |

**Also needed, and it waits for Julie:**
- **G. Mr. Lockwood's and Ms. Costa's 3D looks** (World). Nothing exists yet but their portraits. It goes as Mr. Langford's did: a draft from the portrait, pictures for
  Julie, changes, a yes to upload the color maps, then the figure sitting still at the desk.

### Looking round a home for sale: the player walks there (C)

Department 12's question, answered from the approved plan: "Pick a home **and go there**. The door opens for them" (HOME_BUYING_PLAN.md, section 1, step 3). Nobody is moved there.

1. **Visit** puts the phone away and lays the gold trail to that condo's front door. Walking, biking and driving all work.
2. The bar (**Buy**, **See another**, **Leave**) waits until the player is inside. Then the plain rooms are drawn, with the blinds up and the lights on.
3. From the moment they tap Visit, the building's entrance and that condo's doors open for them, on their own screen.
4. **See another** goes back to Find a Home. The next visit starts from there, often one floor up.
5. The visit ends with **Leave**, with Buy, or when they walk well away (100 studs) after having been inside. Before they've been inside, **Stop directions** ends it, and so does taking a job.
   Visiting itself costs nothing, and holds and saves nothing.

**The phone's part is on main (9dbd20c7), switched off,** tested with a stand-in for Gameplay's part, not in Studio. What it needs from Gameplay:
- `visit(homeId)` answers "you may go", with the front door's position as a second value. Without it the trail leads to the middle of the floor.
- `leave()` also comes after Buy, when the player may be standing in the condo, so **it must not move them.**
- **To try in Turn 3:** the phone asks `HomeController.isHome(homeId)` whether they're inside. By the code that works for a home that isn't theirs.

**One visit, kept on the server by Gameplay, serves the phone, the inside and the doors** (agreed). What Interior Design needs from it:
- on the server, who is visiting which home: a start and an end for each player and `homeId`, or a function to ask. The visitor then gets the plain look's 7 models for that home, and they go again
  after Leave, Buy or 240 studs;
- on the player's screen, the visited `homeId` and a signal when it changes. Then that home is drawn plain, with the building's own blinds hidden and the lights on while they're inside, and cleared on Leave.

**And for another owner of the same condo (F):** Interior Design hides anyone standing in a drawn home who isn't its owner or a guest. Gameplay gives the household and guest list, and stops
two players who can't see each other from bumping into each other.

### Where each condo's doors are, for B, D and E

From the builder's own numbers (`Residential.luau`, AP); the turn reads them in Studio before using them.

| Condo | Its `HomeId` | Floor's top (y) | Front door's middle, at the landing's side | Stand outside it | Start inside | Balcony door's middle |
|---|---|---|---|---|---|---|
| **A2** | LindenApartmentsA2 | 12.8 | x -351, z -1003.7 | x -348.5, z -1003.7 | x -360, z -1003.7 | x -373.4, z -985 |
| **A3** | LindenApartmentsA3 | 12.8 | x -337, z -1003.7 | x -339.5, z -1003.7 | x -328, z -1003.7 | x -314.6, z -985 |
| **A4** | LindenApartmentsA4 | 24.4 | as A2 | as A2 | as A2 | as A2 |
| **A5** | LindenApartmentsA5 | 24.4 | as A3 | as A3 | as A3 | as A3 |

- **The building's glass entrance,** for all four: the middle at x -344, z -985, floor 1.2; stand on the forecourt at x -344, z -981.
- **Starting inside** is in the hall, where nothing may ever stand, 8 in from the front door and clear of its swing. The player faces +z: the living room. In the plan's own terms it's
  x 9.5, z -0.2 from the middle of the floor (x -9.5 in the mirrored two), so it can be worked out from the home's `HomeFloor` part.
- **Both places to stand are in the room list** (Residential, 2027-01-02), so nobody has to work them out: `HomePlans.forHome(homeId).arrive`, with `inside` and `outside`, each `x`, `z`,
  `floorY` and the way to face, from the middle and the top of the home's `Floor0` part, mirrored with the home. `inside` is for starting at home (E), `outside` for the way to a visit (C).
- **The gold trail goes in by the shut doors.** The map's entrance and front doors stop the route finder. `HomeDoors` marks the ones that are the player's, on their own screen, as DoorService marks the
  game's working doors. **Only Studio can show that this works on one player's screen.** If it doesn't, the trail needs the two doorways told, as the Community Center's are (Config/Porches, Gameplay's).
- **The owner's doors, for Turn 3:**
  - Both copies of `HomePlans` go in with the same text: `Shared.Config` and `ServerStorage.WestbridgeKit`.
  - Add the new script `Client.Controllers.HomeDoors`, and its line in `Client` (init), after HomeController's. **The line isn't on main yet, on purpose, and is written in the turn:** a list that names a script Studio doesn't have
    would stop every script after it.
  - `HomeTestEntry`, `HomeTestInside` and `HomeTestService` change with it: while homes are for sale they leave the apartments alone.
  - A bought home's lights stay on while its owner is on the balcony; on main they go off about a stud out. **Built and tested by Interior Design** on branch `interior/balcony-lights` (859de283), not in Studio.
    It changes InteriorController, one of Turn 1's scripts, so it waited for Turn 1. **That's done, so Interior Design can join it to main now.** A terrace joins the same rule when its
    home's plan is written (block B, the townhomes): Residential lists it as a room for "Outdoor", as the balcony is.
  - Gameplay's visit calls `HomeDoors.setVisit(homeId)`, and `setVisit(nil)` when it's over, however it ends. The doors then stay theirs until they're out, so nobody is ever shut in.
  - To play: the gold trail from the street to A2's door and A4's, with every door shut; the rooms still lit behind the glass from A2's balcony, and the front door's handles with the door open (Interior Design looks); in and out of A2 and A3, on foot; Leave from inside, from the balcony and in a doorway; the clear walls on the balcony; a phone's Open buttons in the hall and on the landing.
- **The doors open on the player's own screen only,** as the testers' do, so the server has no door to move. It says whose doors open (`HomeService.homesOf`, and the home being visited).

**Three smaller things Department 12 found** (its page, section 6):
- **Another player's card** would still say "Maplewood Apts 1A" for somebody who lives in a condo (Gameplay). Proposed: the kind of home only, never the address.
- **Shopping didn't say when a piece has no place** in the player's home. Built and on main; it goes in with Turn 1, switched off. The words wait for Julie's yes.
- **The Level 16 card says nothing about homes.** Proposed: a line of its own.

**Going to your home** needs no new page: **Go there** in My Homes lays the gold trail to any home the player has, from Turn 1 on. It leads to the middle of the
home's floor, so in Turn 3 it's walked from the street, up the stairs and through the owner's door.

**Visits between friends come after the opening,** as the approved plan has it ("Home visits come right after the first flat works"). Nothing is built. Until then
only the owner can go in. Section F's work is made so that a guest can be added to a household later.

**The testers' visit has to step aside.** It draws its own rooms in A2, so an owner who is also a tester would see the test look over their own paint. The test entry
leaves the apartments alone while homes are for sale, and the Look switch and its models stay off (on disk, for Turn 3). Until then a test purchase is A4, or A3 for the mirror.

## 4. The tests

HOME_BUYING_PLAN.md, section 6, has the full list. This is where each one runs. **Studio can't save to the real store, so anything about coming back
later needs the live test version.**

| # | Test | Where | Who |
|---|---|---|---|
| 1 | **Money:** paid once, two quick taps, too little cash, a price that changed | Lune today (passing); Turn 5 in Play | Gameplay, QA |
| 1b | **Closing the game at the moment of buying** | Live, with a test save | QA's list, Julie's phone |
| 2 | **A real save:** level 16 or more, owned vehicles, furniture standing in the studio, a run of jobs behind it. Everything still there after buying; back after leaving and rejoining | A copy of such a save in Play, then live | Gameplay makes the copy, QA plays |
| 2a | **The player's own record on the server still takes new values** on that save: Roblox allows 1,024 bytes of them a player, and a full one broke driving on 2026-12-19 | **Measured 2026-12-31 in Turn 1's Plays, passes:** 17 values, about 427 bytes, the same before and after buying a condo and at the wheel with a job running. Homes add nothing to it | Gameplay |
| 2b | **A save from version 5 and one from before furniture** | Play | Gameplay |
| 2c | **Buying while a vehicle is out,** and while a job is running | Turn 5 in Play | Gameplay, QA |
| 3 | **Two players who own the same condo,** inside together: each sees only their own; both use the door; neither is stuck | Two-player Play first, then **two real people, live** | QA, then Julie and one other person |
| 4 | **A player who owns nothing there** can't get in or see in; the glass entrance and A2's door stay shut to them | The same two sessions | QA |
| 5 | **"Not now"** stays quiet, also on another day | Lune (passing); live the day after | QA |
| 6 | **Moving ten times** between the studio and the condo: every piece in place or in storage | Lune (passing); Play | QA |
| 7 | **A real phone:** from the call to the key, both ways round, and how smoothly a furnished condo runs | Live | Julie |
| 8 | **Every body size** through the furnished rooms and the doors, in A2 or A4 and in A3 | Play | QA |
| 9 | **Everything that starts in the studio** for a player who starts at the condo: calls, the first messages, the dog, vehicles, courses, events | Play | Gameplay, QA |
| 10 | **The design visit:** skipped, stopped after a room, finished; walking out while trying a color | Play | Department 12, QA |
| 11 | **No bed or sofa:** both pages say what they cost | Lune (passing); Play | QA |

**Also played in Turn 5, from the save notes:** a look tried at home; a home for sale visited, then back home; Mr. Lockwood's call while getting into the pickup and the forklift on a
phone-size screen; a metal finish bought, Silver put back, the bought one used again for nothing; walking in and out for some minutes, with the lights going off each time.

**Two real people** is the one test we can't do alone. Julie is the only player on Grind Line Test, so condos can open there for Julie before it's done.
It must pass before anyone else plays.

**For the phone in Turn 5** (Department 12):
- every page upright, sideways and on a computer, and turned while it's open;
- the walk to a visit, with a customer's call and a job taken on the way;
- Shopping with a piece that has no place, before and after paying;
- the First Home medal announced once; a player under Level 16; Mr. Lockwood and Mr. Langford both waiting to call.

## 5. Which condos go on sale first

| When | Homes | Price | Why |
|---|---|---|---|
| **At the opening, Level 16** | **A2, A3, A4, A5,** Linden Court Apartments | $20,000 | One inside covers all four. They're the only homes whose rooms are written, so the switch puts these four on sale and nothing else |
| **Next, when block B's inside is approved** | **B1, B2, B3, B4, B5** | $28,000 | A bigger flat with its own plan. Its rooms (Residential) and its inside (Interior Design) aren't made yet. No code change: it joins the list once its rooms are written, so **they're added only after Julie's yes** |

- **Never for sale:** A1 (Ms. Young), 7 Linden Court (Mr. Ellis), and 1, 2 and 3 Willow Crescent (Mrs. Chen, Ms. Vasquez, Mrs. Bennett). The list in the code leaves all five out.
- **If Julie's yes covers A2 only,** the other three come out of `HomePlans.HOMES` before the opening, and go back in after theirs.
- **Most players won't buy on their first day at 16.** By the game's own calls about $11,400 is earned on the way from 15 to 16 (Gameplay, 2026-12-31), so $20,000 comes
  during Level 16. Mr. Lockwood only calls once a player has the cash, so nobody is offered a home too early.
- Townhomes (18) and houses (20) show as "Coming later" with their level. Nothing shows about block B until it's ready.

## 6. Trade-in: condos can open without it

**Yes, with "keep both" only, and trade-in later without changing the saves.**
- It's how the code stands today: `Homes.TRADE_IN` is off, no page offers it, and the server refuses it.
- **At the opening it couldn't be used anyway.** A trade-in is only toward a dearer home, and all four condos cost the same. It first matters with block B, or with
  townhomes at Level 18.
- Each home already saves its price, the day it was bought and the player's level then. So a trade-in can give back the price, more for time or levels, or a part,
  whichever Julie picks, also for condos bought before Julie decided. Selling a home needs the same three.
- **One thing isn't saved:** what a player spent on paint and floors over time. If a home should one day give that back too, it can't be worked out afterwards.
  **So each owned home now keeps one running number, `spent`** (Gameplay, on main 08933123): what was paid for its paint, floors, looks and metal finishes. It needs no new save version, and nobody sees it.

## 7. What needs Julie, in one list (through Executive Development)

| # | What | Holds up |
|---|---|---|
| 1 | **DONE, 2027-01-01: approved.** Walk condo A2 on the phone, and say whether it's finished,** the silver kitchen included. Does the yes count for all four condos in block A? | The opening |
| 2 | **DONE, 2027-01-01: all twelve.** Which places for decorations and furniture, while standing there. Today 31 of the shop's 46 home pieces have no place in the condo, all the decorations among them. **We suggest the six already marked** (a picture by the TV, one on each side of the dining table, one in the hall, one over the bed, and the top of the chest) **and six more:** a rug, an armchair, a bookshelf and a floor lamp in the living room, a picture over the chest, and a picture in the bathroom. Then only the coffee tables have no place, and the small table pieces until the chest is on sale The chest's top takes nothing until the chest is on sale and Gameplay's layouts can stand a piece on another one | The opening, if a bought condo should take a player's own things from the first day |
| 3 | **Mr. Lockwood's and Ms. Costa's 3D looks,** from pictures, then a yes to upload their color maps | Turn 4 |
| 4 | **The four new pieces:** the look of each sample, then a price for each | Selling those pieces. Not the opening |
| 5 | **A second person for an evening's test,** when we get there | Anyone but Julie playing |
| 6 | **Four short texts:** in Shopping before paying, "Condo A2 has no place for this. It would go to your storage."; after paying, "Condo A2 has no place for it, so it's in storage."; on another player's card, only "Condo", "Townhome" or "House"; on the Level 16 card, "Condos for sale" with "Find a Home, in the Home app" | The texts only |
| 7 | **What a home gives back** (trade-in, selling) | Nothing now. It's best settled before townhomes |

**Settled by Executive Development (2026-12-31):** Julie's look at A2 doesn't wait for the server part.
**Also settled (2026-12-31):** the condos' balcony door opens as proposed; the turns' places (section 2); World may draft the two figures after Restaurant Row's fronts are in Studio, Julie sees the drafts before
anything is uploaded. Julie is being asked to walk A2 and pick the places. The texts and prices come later, with things to look at.
**Not needed for the opening:** photos of the homes for the phone (it has drawings), which would need Julie's yes to an exact list.

## 8. Who agreed

| Who | What | Answer |
|---|---|---|
| Gameplay | Turn 1's steps, sections 3 (C, D, E, F), 4 and 6 | **Yes, 2026-12-31.** It leads Turn 1, takes C, D, E and F's server part (none is on a branch yet), added `spent`, and added tests 2a and 2c |
| Department 12 | Turn 1's phone scripts, Turn 5, section 3 (C, D) | **Yes, 2026-12-31,** with small changes, all in this page. The walk to a visit is built |
| Interior Design | Section 3 (A, C, F), Turn 2 | **Yes, 2026-12-31.** Its inside is on main; it takes its parts of C and F, and has nothing left to build for Julie's walk through A2 |
