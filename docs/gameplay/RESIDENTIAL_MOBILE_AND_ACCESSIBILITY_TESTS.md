# Westbridge homes: mobile performance and accessibility tests before the other 12 townhomes

QA and Residential, for Julie's approvals of 2026-12-20
([APPROVALS_2026-12-20_RESIDENTIAL.md](../world/APPROVALS_2026-12-20_RESIDENTIAL.md), items 1, 4 and
6).

- **Her rule:** the remaining 12 townhomes are built only after these tests pass and World's
  window-box flower pass is done. After that, Residential carries on without another design
  approval.
- **What Julie hears:** only failed tests and real blockers.
- **Status:** a plan. Nothing has been run yet.

## What's tested

What Residential built in slot 12g (2026-12-20). It's in Studio's place and in every save since
version 100 (Residential confirmed, 2026-12-20):
- **north townhomes 1 to 4:** `Workspace.Westbridge.Residential.Townhomes.LindenCourt01`–`04`, joined.
  Each has 570–582 parts and one light, none casting a shadow.
- **apartment block A:** `Apartments.LindenCourtApartmentsA`, five flats, stairs only. It has 1,519
  parts and 9 lights, none casting a shadow.
- **The builder in that save** is `WestbridgeKit.Residential` from eac6418 (118,448 bytes). Main's
  later builder changes only add the detached house and an optional door-casing width. The
  townhomes and the flats build the same.
- **The window boxes** have today's flowers. World's lighter candidates are only in
  `ServerStorage.LandscapingCandidates`.
- **Next to join the matrix:** the detached house prototype, `WillowCrescent1` (32 × 26), once it's
  built (it waits for a Studio turn). Its routes are in `Residential.check()`:
  - the front hall to the living room;
  - up the 4.2 stair;
  - along the 3.6 gallery to Bedroom 2, the study, and through the dressing room into Bedroom 1.

Each test runs in a **Play only**. Nothing is saved and nothing in Edit mode changes. Anything added
for a test (a copied home, a second character, a different avatar) disappears when the Play stops.

## 1. Mobile performance, measured cumulatively

This keeps QA's method of 2026-12-19
([HOME_PROTOTYPES_MEASURING.md](HOME_PROTOTYPES_MEASURING.md)), with Julie's change: **performance is
measured cumulatively as buildings are added, not one prototype at a time.**

**What's read**, the same way at every stage:
- **Views:** triangles and draw calls at each of Residential's views (`Residential.VIEWS`: townhome 1
  from the courtyard and from Market Street, its living room, hall and stair, and main bedroom;
  block A from the courtyard, its entrance, lobby, flat A2's living room, and from Market Street).
  Shadows are listed apart.
- **H6:** the new district view from the Loop at Market Street, looking east along it. This shows the
  whole row and the blocks together. It's the view that grows with every stage.
- **Memory:** the player's memory by category (textures, meshes, parts, physics, instances), and
  Studio's frame time at the same views. These are compared only with other Studio readings.
- **Counts:** parts, MeshParts, unique meshes and textures, lights, and lights casting shadows.
- **Phone screens:** every view on the iPhone 7 and iPhone 17 Pro emulators, so the framing is a
  phone's.
  - The graphics mode is read and recorded, never set by script.
  - The emulators show a phone's screen, not its processor, so the phone's real frame rate and
    memory come from Julie's phone (below).

**The stages.** Each is read at the end of the Studio turn that builds it:

| Stage | What's in the place | Read by |
|---|---|---|
| **S0** | The baseline: the residential buildings taken out in the measuring Play only | QA's first turn |
| **S1** | Today: townhomes 1 to 4 and block A, with today's window boxes | QA's first turn |
| **S2** | S1 with World's lighter phlox and catmint in the window boxes | the turn after World's flower pass |
| **S3** | Plus townhomes 5 to 8, the rest of the north row | Residential's building turn |
| **S4** | Plus townhomes 9 to 16, the south row | Residential's building turn |
| **S5, S6 …** | Plus block B, then the detached homes, as each is built | each building turn |

**At every stage:**
- **A cumulative table:** each view's reading, what this stage added, and the total over S0.
- **The copy test:** in the measuring Play only, one more townhome is copied onto the next lot and the
  views are read again.
- **A projection:** what one more home adds, times the homes still to come, so the full district is
  known before it's built.

**Pass lines** (measured in Studio):
- **Draw calls:** no view over Roblox's reference points of 800,000 triangles and 600 draw calls a
  view without shadows. These are the performance guide's, used for every Westbridge checkpoint.
- **Shadows:** no light casts a shadow.
- **Copies:** a copied townhome adds far fewer draw calls than the first one did. If it adds about
  the same, its pieces aren't shared, and that's fixed before copying.
- **Planting:** at most 30,000 triangles a lot.
- **The plan's budget** (WESTBRIDGE_RESIDENTIAL_PLAN.md, section 5): townhomes 4,000 parts for the 16,
  apartments 3,600 for the two blocks.
  - **Watch this one:** the townhomes are now 570–582 parts each (548 on 2026-12-19), against about
    250 each in the plan. Sixteen at that size would be about 9,200.
  - S1's projection decides it. If it goes over:
    1. Residential first merges static detail before copying (the stairs alone are about 140 parts
       a home). This doesn't change the look.
    2. Only if that isn't enough do the plan's own fallbacks apply, in its order. Those change the
       look, so that goes to Executive Development as a real blocker.

**On Julie's phone** (the only step that needs her):
- **The build:** townhomes 1 to 4 and block A are already in it. They went into her publish of
  version 100 (12g, main eac6418) and every build since, up to version 105 (Executive Development,
  2026-12-20). So her check doesn't wait for a new save.
- **When:** her next private playtest, before the other 12 townhomes are copied. It's on today's
  flowers. The lighter ones (S2) come later.
- **What:** section 4's checklist, about 10 minutes. Executive Development gives it to her once.
- **Good:**
  - 30 frames a second or better at every spot, and no clear drop from her last readings;
  - memory settles when she comes back;
  - nothing pops in close by.
- **Real two-thumb movement:** outside, on this build. Inside townhome 1 and flat A2 only once a
  tester can get in (section 4, part B).

## 2. Accessibility (Julie's list)

**The routes** are Residential's 6.9-tall test of slot 12g. The homes were re-planned in 12ac
(approved by Julie, 2026-12-21), so some of the rooms below have changed. Today's rooms are in
section 4, part B, and the routes here are read again against them before this matrix runs.
- **Townhome 1:** in at the front door, along the hall, into the living room and the WC, up and down
  both stairs on every floor, into Bedroom 2, the main bedroom and the en-suite, then out at the
  glazed back door onto the terrace.
  - **The WC is entered straight from the hall** (lx 3 → 8.2 at lz 15.3). Coming at it on a
    diagonal catches the door frame. That's normal, so it's noted, not failed.
  - **The tightest headroom is at the WC basin:** 7.25 above the floor, under the stair. A 6.9 avatar
    has about 1 to spare, so the tallest avatar in the matrix is checked standing there.
- **Flat A2:** in at block A's entrance, through the lobby, up the stairs to the flat door, into each
  room and the bathroom.
- **Townhomes 2 to 4:** the front door and the first stair. They're the same plan, so this checks that
  the copies match.

**The outside doors stay shut.** That's the standard's "Both outside doors stay shut until buying
exists". It was checked read only in Studio's place on 2026-12-20, nothing changed. These pieces
collide:
- each home's Door.Front slab (3.80 × 7.50);
- townhome 1's Door.Back;
- block A's EntranceGlass and EntranceFrame.

Nothing in the game opens them, so nobody gets in, owner or not (Residential agrees).
- **Residential's 12g walk:** a probe set townhome 1's Door.Front slab to CanCollide false and
  Transparency 0.6, in the Play only.
- **From 12t:** QA's Plays use the owner-only test entry instead (section 5). Studio's account is
  the owner, so it shows in a one-player Studio Play. Until then, a probe does the same as
  Residential's, in the Play only.
- **Left shut, outside the routes:**
  - the flats' balcony doors (two glazed leaves). The balconies are outside only for now;
  - the bike room's door (`Door.BikeRoom`). It's a shared space with no use yet, so it waits until
    bikes are stored there.

**How the walks are driven in Studio:**
- **The scripted walks** use `Humanoid:MoveTo` waypoints, as Residential's did.
  PathfindingService's default agent doesn't fit through the 4.2 door, so it isn't used.
- **The phone part (2.3)** uses the emulator's touch thumbstick, by hand.

**The avatar matrix**, from Julie's 2026-12-19 rule (realistic test conditions):
- **Body types:**
  - standard R15;
  - realistic (Rthro) at the tallest scale (the 6.9 one);
  - slender;
  - blocky;
  - the widest and deepest scales Roblox allows.
- **Setup:** each is applied in the Play with a HumanoidDescription. Nothing is bought, and Julie's
  own avatar and the game's avatar settings aren't touched.
- **Each also in the outfits below,** and on a real Level 11 save (owned bike, tools, the phone).

**Pass, on every route:**
- the character never catches, sticks or has to jump;
- no body part goes through a wall;
- every door and stair is used without steering round the frame;
- an accessory showing through a wall during normal movement is **noted** (Roblox accessories don't
  collide), not failed, unless it shows inside a neighbour's home.

| # | Julie's check | How it's tested | Pass |
|---|---|---|---|
| 2.1 | **Avatars wearing backpacks** | Each body type with a large catalog backpack (the BackAccessory slot). Also the game's own carried things: a held tool (blower, broom), and the grocery and leaf bags in the hands. | As above. The pack doesn't push the camera into the walls in the hall, the WC or on the stairs. |
| 2.2 | **Layered clothing and accessories** | A long layered coat, a wide layered dress or skirt, large hair, and shoulder and waist accessories, on each body type | As above, through every door and stair turn |
| 2.3 | **Phone navigation** | **In Studio:** the iPhone 7 and iPhone 17 Pro emulators, with the touch thumbstick only (no keyboard), through every route. Tap the phone button inside, and use any prompt (doors, furniture spots) from the touch screen. **On Julie's phone:** the outsides now, and one walk of townhome 1 and flat A2 once testers can get in (section 4). | Every route can be walked with the thumbstick, every prompt can be tapped, and the phone opens and closes inside. Julie reports only problems. |
| 2.4 | **The camera on stairs and in small rooms** | Up and down every flight, turning at each landing, then into the WC, the en-suite, the laundry closet and the halls. Added by Residential: block A's core stair at both half landings under the tall stair window (the narrowest turn in the flats), and standing inside flat A2 at its balcony door. On both phone sizes, at the default zoom and fully zoomed out. The camera's position is logged against the home's walls each frame. The occlusion mode is recorded. | The camera never stops inside a wall or **inside a neighbour's home**: interiors are private to their owner and guests (Julie, 2026-12-19). The character stays in view, or the camera goes cleanly to first person. No shaking back and forth at a landing. |
| 2.5 | **Furnished interiors** | After Interior Design places the furniture in townhome 1 and flat A2 (final pieces, or same-size stand-ins), the routes are walked again with the widest avatar, a backpack and a layered coat | The approved clearances stay clear: doors 3.2 clear, the WC and en-suite 3.0, halls 3.9–4.0, stairs 3.6 between the handrails. Every room and furniture spot can be reached. The furniture doesn't trap the camera (2.4 again). Julie's rule: furniture never takes the circulation routes. |
| 2.6 | **Two players and visitors** | **In a Play:** a second character in the players' own collision group walks each route the other way: passing on the stairs, in the halls and in the doorways. **With two real players:** Studio's two-player test (Test → Clients and Servers → 2 Players) is joined to the next two-player session that's already planned, rather than one of its own. | The players pass through each other (Julie's decision of 2026-12-12), so nobody is ever blocked. Both cameras stay out of the walls with another player close by in a small room. A visitor can walk in and out of every built home. **Visits as a feature** (owners, guests, privacy) don't exist yet. They're tested when Residential's housing plan builds them. |

## 3. Studio turns, to agree with Residential

Each is a short claim on the IN STUDIO NOW line, a Play only, freed straight after.

| Turn | Who | About | What |
|---|---|---|---|
| R-QA1 | QA | 45 minutes | S0 and S1: the cumulative readings, the copy test and the projection, on both phone sizes |
| R-QA2 | QA | 60 minutes | Accessibility 2.1–2.4 and 2.6 (the one-Play part), the avatar matrix on both phone sizes |
| R-QA3 | QA | 20 minutes | S2, after World's flower pass |
| R-QA4 | QA | 30 minutes | 2.5, after Interior Design's furniture is in townhome 1 and flat A2 |
| Each building turn | Residential, with QA checking | 15–20 minutes at the end | The next stage's readings (S3, S4 …), done the same way so they add up |
| On the phone | Julie | about 10 minutes, in a playtest she's already doing | Section 4: part A on today's build, part B once testers can get in |

- **Agreed with Residential (2026-12-20):** QA runs R-QA1 to R-QA4 as planned. In each building
  turn, Residential takes the next stage's readings QA's way (the same views, H6, the counts and the
  copy test), and QA checks they add up.
- **The order:** R-QA1 and R-QA2 as soon as there's a turn: today's homes are already built. R-QA3 and
  R-QA4 when those pieces arrive.
- **Residential waits on S1's projection** for the part count before copying.
- **The other 12 townhomes go ahead when:** R-QA1 to R-QA4 pass, the flower pass is done, and
  Julie's phone check passes. Her list puts "Physical mobile device navigation" before the copies.
- **Her phone check, part A** (outsides and readings), can be done on today's build (versions
  100–105).
- **Part B** (walking inside) needs a way in for testers, published to Grind Line Test (section 4).

**Where the turns stand (2026-12-22).** Julie's condition for townhomes 5–14 is that the mobile
performance and accessibility tests pass. Her phone check has passed (section 4); none of QA's four
turns has run as planned:
- **R-QA1 (S0 and S1):** not run.
  - QA's 12ac repeat read the counts and the 17 views of the re-planned homes
    (HOME_PROTOTYPES_MEASURING.md, Results). Those agree with Residential's within 0.1%.
  - Still to come: S0, the copy test, the projection by views, and the phone-size framing.
- **R-QA2 (accessibility 2.1–2.4 and 2.6):** not run. (Run on 2026-12-24: see below.)
- **R-QA3 (S2, the lighter flowers):** not run. Julie chose those flowers (2026-12-22). (Residential
  read it, and QA checked it, on 2026-12-24: see below.)
- **R-QA4 (2.5, furnished):** not run. No furniture is in townhome 1 or flat A2 yet. (Run with
  stand-ins on 2026-12-24: see below.)

**Changed with Residential (2026-12-22):**
- **R-QA1 and R-QA3:** Residential reads them in its next Studio turn, QA's way, in its one Play,
  and QA checks the figures add up. The Play reads:
  - S0: the residential buildings taken out, in that Play only;
  - the homes with the lighter flowers: the views and H6, the counts, memory by category, lights
    casting shadows, and planting triangles lot by lot;
  - the copy test and the projection.
  - As the lighter flowers go in first, that one reading stands for S1 and S2.
  - If townhomes 1 to 4 are rebuilt with the combined stairs, the readings are taken on that build,
    the one that gets copied.
- **R-QA2:** QA's turn, after Residential's, so it walks the stairs that get copied. The routes are
  read again against today's rooms (section 4, part B) first. The views' phone-size framing joins
  it, on the same two emulators.
- **R-QA4 (2.5) joins R-QA2's Play** (approved by Executive Development, 2026-12-23), so it doesn't
  wait for the interior to be built:
  - stand-ins the same size and height as the real pieces go on Interior Design's approved spots in
    townhome 1 and flat A2, in the Play only, with nothing left in Edit. The spots are in
    Residential's 12ac plan sheets, with Interior Design's corrections in
    SWAPPABLE_INTERIOR_STANDARD.md, "The re-plans' spots"; the sizes are in the standard's section 5;
  - the walk uses the widest avatar with a backpack on, and checks the doors and both ends of each
    stair;
  - the results say plainly that it was done with stand-ins. Interior Design repeats the walk with
    the real furniture later.
- **2.6, two players:**
  - **In Studio (R-QA2's Play):** a second character in the players' collision group passes on the
    stairs, in the halls and in the doorways. The players pass through each other (Julie's decision
    of 2026-12-12), and the test entry changes only the tapper's screen (12t and 12z).
  - **With two real players (Executive Development, 2026-12-23):** Executive Development gives the
    two-player test to Julie with the build that has the new stairs. Townhomes 5 to 14 wait for it
    as well as for QA's Studio checks, unless Julie says otherwise. Houses 2 and 3 don't wait for it.
    (QA had proposed that Studio's second character covers it; Executive Development kept Julie's
    test.)

**R-QA2 and R-QA4, run (QA, 2026-12-24, one Play, Studio 118eb278).**
- **The build:** townhomes 1 to 4 with separate flights. Residential took the combined stairs out
  because they cost more draw calls, so these are the stairs that get copied. Houses 1 to 3 had the
  bigger rooms. Nothing was saved or reverted, and Edit didn't change: the digest was 206 / 13628 /
  1082114129 before and after, with 5,771 residential parts.
- **How it was walked:**
  - A path finder laid out each route for each body. It keeps the torso only just clear of the
    walls, so the walks hug the walls: the worst case.
  - The character then walked the path with physics (MoveTo).
  - Logged each frame: catches, jumps, body parts and accessories inside parts, the camera inside a
    part or a neighbour's home, and the camera jumping in and back out.
- **Bodies:** the Studio avatar's scales (standard; tallest Rthro at height 1.05; slender at width
  0.7 and proportion 1; widest at height 1.05 with width and depth 1), plus default blocky parts.
  Each body carried a backpack, a coat, a dress, large hair, both shoulders, a waist piece and a
  held rake. **Stand-ins, said plainly:** the accessories were plain boxes fitted to each body, not
  catalog items and not real layered clothing. The layered shoes were left out of the accessory
  checks, because their cages hang below the floor.
- **Routes:** all of section 2's routes.
  - Townhome 1: every room on all three floors, both stairs, out to the terrace.
  - Townhomes 2 to 4: the front door and the first stair. Their doors were opened by a client probe
    in the Play only.
  - Flat A2: block A's entrance, the lobby, the core stair, A2's door and every room.
  - House 1: the hall, the ground-floor rooms, the stair and the upstairs rooms.
- **2.1 and 2.2, passed.** Every body walked every route with no catch, no jump and no steering.
  - No torso, head or leg went into a wall.
  - Arms and hands grazed partitions, handrails and door casings, at most 0.20 studs in (the
    partitions are 0.4 thick). Never through.
  - The head touched a stair tread by up to 0.10 a few times. It didn't happen again in a logged
    rerun.
  - No accessory showed inside a neighbour's home.
  - My first coat and dress were too long: their hems went 1.9 below A2's floor into flat A1. That
    was my stand-in's fault. With body-fitted ones it doesn't happen.
  - The path finder refused blocky's widest torso on townhome 4's first flight. Walked with
    physics, it went through fine: the refusal was the finder being strict, not the stair.
- **2.4, the camera:** the occlusion mode is Zoom and the maximum zoom is 400. It was checked at
  default zoom and fully zoomed out.
  - **Walls and neighbours: passed.** The camera never went inside a neighbour's home. It was
    never inside a wall except for four single frames, each 0.11 to 0.17 studs in: townhome 1's
    kitchen window lining, townhome 4's partition, house 1's siding and block A's core spine.
  - **Landings: a finding for Residential.** It's not a steady shake. The camera jumps in and back
    out:
    - townhomes' stairs: never. The camera stays close (median 2.7 studs).
    - block A's half-landing under the stair window: 2 times at default zoom, 7 times fully zoomed
      out. Fully zoomed out, the camera swings out through the stair window to full distance and
      back.
    - house 1's stair: 2 times at default zoom, 6 times fully zoomed out.
    - These counts came from Studio in the background (13 to 21 fps).
- **2.6 (the one-Play part): passed.**
  - The second character was in the Players group, which passes through itself.
  - It went through the player on townhome 1's first flight (0.43 studs apart), at A2's door
    (0.33) and at townhome 1's front door (0.21). No catch.
  - The two-player test stays Julie's.
- **2.3 on the phones (iPhone 7 and iPhone 17 Pro, sideways): passed.**
  - The thumbstick walked the widest body, with its kit, from the path up the stoop and through
    townhome 1's front door into the hall. No jump, and no steering round the frame.
  - Tapping the phone button inside opens and closes the phone.
  - Tapping the test-entry prompt works.
  - The level-up card at Level 11 closes with a tap.
  - Tap points: GUI coordinates on the iPhone 7; minus (62, 20) on the Pro.
  - **Not covered:**
    - the prompt's look: its billboard doesn't show in screen captures;
    - holding the phones upright;
    - each body on each phone: the matrix was walked at desktop size, and only the widest body
      walked on the phones;
    - a Level 11 save for the matrix walks: the save was Level 1 for those and Level 11, set with
      the dev panel's SetLevel, for the phone walks.
- **The views' phone-size framing:** all 12 views of townhome 1, block A and the district, on both
  phones.
  - Block A's views and the district fit.
  - Townhome 1 "from the courtyard" shows only the front door and window. "From Market Street"
    shows only the back wall.
  - Flat A2's living room was dark at that game time.
  - The HUD and the tester buttons sit over the frame's edges.
  - **Not framed:** house 1's five views and houses 2 and 3's. Their positions come from the build
    script's turned frames, and I didn't work them out in Play.
- **R-QA4 (2.5, furnished): passed, with two findings.**
  - Residential's script placed all 34 stand-ins, with no MISSING and no TOO BIG.
  - The widest body, with its full kit and the rake, walked townhome 1 and flat A2 furnished: no
    catch, no jump.
  - 32 of 34 pieces can be reached. Two can't be used properly:
    - **Townhome 1's WC basin:** the toilet stand-in (3.4 × 2.0, Residential's estimate) leaves 1.4
      studs between it and the WC's front wall. The widest body (torso 1.9) gets no closer than 3.2
      studs to the basin; a slender one (1.3) gets through.
    - **Flat A2's wardrobe 1:** the chest stands in front of it. It can be reached only from its
      corner, 1.3 studs away.
  - The doors', halls' and stairs' clear widths weren't measured again. The walk shows only that
    they let the widest body through.
  - **Not covered:** flat A2's bath, toilet and basin (no spots on sheet 31), and the real
    furniture (Interior Design walks that later).

**Residential's answers (2026-12-24), and what QA still has to do.** None of the answers changes a
wall or a stair.
- **The camera on the landings:**
  - Residential keeps the building as it is.
  - Its reading, not tested: Roblox's camera ignores see-through parts, so on block A's half-landing
    it can go through the stair window's glass.
  - **QA:** look again on a phone emulator at a normal frame rate (the run was at 13 to 21 fps),
    at default zoom. If the jumps are still noticeable, Residential asks Gameplay about a closer
    camera limit inside the homes.
- **The WC basin and wardrobe 1:** Residential has proposed two moves to Interior Design, which owns
  the spots:
  - the toilet 0.8 towards the back wall, which leaves 2.2 beside it;
  - A2's chest to lz 20.4–24.0, which leaves 2.4 in front of the wardrobe.
  - **QA:** walk both with the widest body once Interior Design agrees.
- **The north row's 155 to 100 draw calls:**
  - Residential can't prove the cause. The likeliest reason is that the fifth home hides part of the
    town behind the row. Its 2026-12-19 readings did the same: 103 with the buildings in, 193 with
    them hidden.
  - Residential repeats the pair on its next turn. The figure that matters for copying is the
    district's: 3 more draw calls.
- **The framing:**
  - The views stay as fixed measuring views, so the readings stay comparable. They aren't meant as
    pictures. Since the fronts moved 6 into the courtyard, the townhome views stand only 10 and 14
    from the walls.
  - **QA:** frame the houses' views at phone size. Residential gave their positions (camera, then
    target):
    - house 1, crescent: (-500, 7, -1104) to (-540, 12, -1092);
    - house 1, porch: (-522, 7.5, -1082) to (-534, 8, -1092);
    - house 1, living room: (-537, 7.5, -1097.5) to (-554, 6, -1105);
    - house 1, hall and stair: (-536.5, 7.5, -1090.5) to (-550, 10, -1094);
    - house 1, back garden: (-567, 6, -1074) to (-556, 6, -1100);
    - house 2, crescent: (-500, 7, -1162) to (-540, 12, -1150);
    - house 3, crescent: (-500, 7, -1196) to (-540, 12, -1208).
- **Planting:**
  - The townhomes stay over the 30,000 line: no swap to plants already approved gets them under it.
    Residential puts this to Julie through Executive Development.
  - The houses are under the line in the builder (bb7a613: 10,982, and about 26,360 for the
    cottages), but not in Studio yet. House 3 is re-measured on Residential's next turn.

**Residential's next turn (2026-12-24, main b71cd9c), checked by QA.** All figures are triangles /
draw calls. Every view is under 800,000 / 600.
- **The north row's drop from 155 to 100 is real.** A fifth townhome was put in and taken out three
  times in one Play:
  - four homes: 465,545 / 156, then 466,394 / 155 twice;
  - five homes: 488,104 / 100, then 488,288 / 101 twice.
  - Triangles go up and draw calls go down every time. That fits the fifth home hiding part of the
    town behind the row.
  - The district went from 371,329 / 262 to between 400,215 / 264 and 409,229 / 268.
  - **Closed.**
- **House 3, read again:** 134,648 / 108 from the crescent (134,249 / 109 before). No old ground
  shows between the lawns and the sidewalk at houses 1 to 3.
- **House 1, rebuilt with its garden beds:**
  - from the crescent: 249,716 / 100 and 256,997 / 112;
  - the porch: 266,697 / 128;
  - the back garden: 225,116 / 117.
- **House 2** from the crescent: 280,200 / 130.
- **The crescent's west side:** 280,753 / 193.
- **Lights:** 724, of which 43 cast shadows, as before.
- **Residential parts:** 5,767.
- **Still to walk:** Interior Design's two moved spots, the toilet and A2's chest (main bb985c5,
  agreed). The stand-ins' new boxes from Residential, as x1, z1, x2, z2:
  - townhome WC toilet: 10.7, 20.1, 14.1, 22.1 (was 10.7, 19.3, 14.1, 21.3);
  - flat A2 chest: 1, 20.4, 3, 24.0 (was 1, 18.4, 3, 22.0).
  - The tightest place in A2 is now the way in beside the bed: 2.8 between the chest's end and the
    bed's foot corner.
  - Block B's chest also moves (1, 22.4, 3, 26.0). Block B isn't built yet.

**R-QA1 and R-QA3, Residential's readings checked by QA (2026-12-24).**
- **Views: passed.** Every view with homes in it is under 800,000 triangles and 600 draw calls.
  - S0's Market Street view at block A reads 1,060,226 triangles. That's the city behind, with no
    homes in front of it: with the homes in, the same view reads 71,578.
- **Shadows: passed.** 43 lights cast shadows, none of them in the homes.
- **The copy test: passed.**
  - Another home adds 22,610 triangles and 3 draw calls to the district, so the pieces are shared.
  - To ask Residential: the north row's draw calls fell from 155 to 100 with the extra home.
- **Planting: fails the 30,000-a-lot line.**
  - Townhome 1: 60,270. Townhomes 2 to 4: 51,282 each.
  - Houses 1 to 3: 47,814, 67,750 and 83,856. These were already known, and Julie decides before
    houses 4 to 9.
- **Parts:** the forecast is about 16,400 against the 16,000 budget, about 2.5% over.
- **Memory:** it can't be compared. The readings come from two Plays, with the editor's memory
  included.
- **Not read again after house 3's changes.**
- **Headroom:** Residential's check aims wrong on turned homes, where it reads 0.4 and 0.5. Measured
  separately, it's 7.47.

**Reported:**
- each turn's results go to Executive Development and Residential, in QA's notes and here;
- Julie hears only a failed test or a real blocker.

## 4. Julie's phone check (as she reads it)

For Executive Development to give Julie once.

**PASSED on Julie's word (2026-12-22, version 119; she told Residential, which relayed it):** parts
A and B are completed and approved. She sent no readings and no problems, so there are no figures
to record, and the phone columns in HOME_PROTOTYPES_MEASURING.md stay empty. She also chose World's
lighter window-box flowers.

> **The Linden Court homes on your phone: about 10 minutes**
>
> This checks how the new homes run on a real phone, before the other 12 townhomes are built. It's
> on Grind Line Test, with your own save. The homes are already in the build you have.
>
> **Before you start**
> 1. Join Grind Line Test.
> 2. Go **Off duty** in your phone, so no call rings, then put the phone away.
> 3. Turn on **Performance Stats**: the Roblox menu → Settings → Performance Stats. The bar shows
>    Mem, CPU, GPU and Ping.
>
> **At each reading:** stand still, look round slowly for 10 seconds, then write down Mem, CPU, GPU
> and Ping. If you see orange or red bars when you tap a figure, note whether they're brief or last
> 10 seconds or more.
>
> **Getting there:** ride north up Westbridge Boulevard past Gateway Drive and Commerce Way. At the
> third cross street, **Market Street**, turn left. Ride west along it, through Downtown, to the end,
> where it meets the Loop. The apartment block and then the row of four townhomes are on your left.
> On the way in, watch for anything popping in close by, or a stutter as the homes come into view.
>
> | # | Where | Mem (MB) | CPU (ms) | GPU (ms) | Ping | Slow frames? |
> |---|---|---|---|---|---|---|
> | 1 | **Market Street at the Loop.** Stand at the corner and look east along Market Street, back the way you came, with the townhomes' backs on your right | | | | | |
> | 2 | **Behind townhome 1.** On Market Street's sidewalk, behind the end townhome nearest the Loop, facing its terrace and glazed back door | | | | | |
> | 3 | **The townhome courtyard.** Walk in from the Loop along the path between the two rows of homes. Stand on the lawn in front of townhome 1 (the first home, by the Loop), facing its front door. Then walk up to its door and along all four front gardens with the thumbstick | | | | | |
> | 4 | **The apartment courtyard.** Walk out of the courtyard to Linden Court, cross it, and stand in the apartment courtyard facing the block's glass entrance under the LINDEN COURT APARTMENTS canopy. Then walk up the ramp to the entrance | | | | | |
> | 5 | **Market Street beside the apartments.** Back out to Market Street, on the sidewalk beside the apartment block | | | | | |
> | 6 | **Westbridge Boulevard at Gateway Drive.** Ride there, then read | | | | | |
> | 7 | **Market Street at the Loop again,** as reading 1 | | | | | |
>
> **For comparison:**
> - These spots haven't been read before.
> - Your last readings in Westbridge were on December 17, riding round Commerce Park and Town Hall:
>   - memory 1,169 to 1,211 MB, falling as you rode;
>   - CPU 15.4 to 17.3 ms and GPU 13.2 to 15.5 ms, about 58 to 60 frames a second;
>   - ping 33 to 34 ms.
> - Junction and Motor Row have been added since. Your own line from then still stands: if memory
>   passes about 1,200 MB, Downtown gets smaller (your call).
>
> **Good:**
> - **Frame rate:** CPU and GPU both under 33 ms at every spot (30 frames a second or better),
>   ideally near December 17's 58 to 60.
> - **Slow frames:** none lasting 10 seconds or more.
> - **Memory:** reading 7 back near reading 1, not only climbing.
> - **Riding in:** nothing pops in close by, and no stutter as the homes come into view.
> - **On foot:** on the garden paths, the townhome steps, the courtyard path and the apartment ramp,
>   you never catch on anything or have to jump.
>
> **Send back:** the seven readings, plus anything that went wrong. Nothing else is needed.

**Part B: walking inside (the test entry is in version 119).**
- **Why it's separate:** the outside doors are shut for everyone in this build (section 2). So
  Julie's own walk inside, the "Physical mobile device navigation" on her list, needs a way in.
- **Decided (Executive Development, 2026-12-20):** Residential builds an owner-only test entry in
  its 12t turn. It's on the pre-launch removal list (roadmap 8d27bf1). QA checks it before the save
  (section 5; the fifth door and the live server in PRE_SAVE_PASS_NEXT 12z, the listed tester in
  12z2).
- **When she gets it:** version 119 is published (Julie, 2026-12-22), so parts A and B can be done
  now. Residential gives Julie the steps in chat (2026-12-22).
- **Getting in:** at each of the five doors, she taps **Open** on the "Test entry" prompt. It shows
  for her as a listed tester. The door opens on her screen only. She taps **Close** on the way out.
  The five doors:
  - townhome 1's front door and its glazed back door;
  - block A's glass entrance and flat A2's front door;
  - the detached house's front door, 1 Willow Crescent (the crescent's first house, off Market
    Street).
- **Then she walks, with the thumbstick** (the rooms as re-planned in 12ac, approved by Julie on
  2026-12-21; corrected here 2026-12-22, as this list first named the rooms from before it):
  - **townhome 1:**
    - in at the front door to the living room at the front, the hall and the WC under the stair,
      and the garden room at the back (a spare room);
    - up both stairs: on the first floor the kitchen at the front and a spare room at the back; on
      the second the main bedroom at the front and the bathroom (with the laundry) at the back;
    - then out through the garden room's glazed back door to the terrace;
    - there's no Bedroom 2 or en-suite now.
  - **flat A2:** in at block A's glass entrance, through the lobby, up the stairs to flat A2's door.
    Inside: the living room and kitchen across the front with the dining end, the hall, the
    bedroom, the bathroom and the laundry closet. The balcony door stays shut.
  - **1 Willow Crescent:** in at the front door, then:
    - the living room and kitchen across the front, and a spare room and the stair at the back;
    - upstairs, the bathroom and the bedroom, and a spare room;
    - back out at the front door (the back door stays shut).
- **Good:**
  - she never catches or gets stuck;
  - on the stairs and in the WC and the bathrooms, the camera never stops inside a wall or shows
    the home next door;
  - the phone opens and closes inside.
- **What she sends:** problems only.

## 5. Checking the owner-only test entry (Residential's 12t, before the save)

**What it is** (Executive Development and Residential, 2026-12-20):
- **A client piece only:** no remote, no saved data, nothing on the Player.
- **Who sees it:** only the game's owner, on Grind Line Test, and the same in Studio. No user id or
  name is written anywhere.
- **The gate** is a plain function:
  `HomeTestEntry.allowed(placeId, creatorType, creatorId, userId)`.
  - It's true only when all of these hold: the place is Grind Line Test, the game is owned by a
    user, the creator id is above 0, and the player is that creator.
  - `Start` calls it with the game's own values and does nothing else unless it's true.
  - There's no Studio or group fallback (Executive Development's rule).
  - The place id is the same named constant that DriveTestService and TesterSaveService already
    use.
- **The doors:** a prompt reading **Open**, object **"Test entry"**, on four doors: townhome 1's front
  and back doors, block A's entrance, and flat A2's door.
  - The front and back doors swing open on the owner's screen only.
  - The entrance's glass goes clear and passable on that screen.
  - **Close** puts each back.
  - Everyone else still sees them shut.
- **Removal:** it comes out before launch (roadmap 8d27bf1).

**Read in Studio's place, read only** (2026-12-20):
- The place belongs to a user, not a group, so `game.CreatorId` is a user's id. A group-owned place
  would make the check fail closed for everyone.
- Studio's account is that owner, so the prompts show in QA's and Residential's own Studio Plays.
- Studio's two-player test players aren't the owner, so they get no prompts. A non-owner's refusal
  can be seen in Studio there, or by calling the gate in a Play.

**Residential's draft, read by QA** (`HomeTestEntry.draft.luau` in the shared notes, sha1 0de9449d,
2026-12-20). It matches the design:
- **The gate:** a non-owner, an unpublished copy (place 0), the live game and a group-owned place all
  give false.
- **It only runs on the player's own screen:** it moves, hides or un-collides the door pieces there,
  and writes nothing to the server.
- **The four targets** are all found in Studio's place, by the names and tags the draft looks for
  (read only, 2026-12-20). Each front door has one `Door.Front`. Block A carries its `ApartmentBlock`
  tag.

**To see in the Play,** because only a Play shows them:
- **The front doors** swing round their Hinge the way DoorService's doors do. Townhome 1's must go
  into the hall and flat A2's into the flat, clear of the opening.
- **The back door's** Leaf, Glass and Handle swing round a pivot worked out from the Threshold.
  - The leaf must go into the kitchen, not through the wall or the counter.
  - The Trim and the Threshold stay solid: the character must step over the threshold without
    catching or jumping.
- **The entrance:** the whole glass sheet and the whole frame go clear, sidelights and transom
  included. That's fine for a test entry, but it's not a door swinging.

**Pass lines, all before the save.** Each is marked "verified in Studio" or "by reading the code".

1. **The owner gets in** (Studio Play, both phone emulators):
   - the four "Test entry" prompts show, and each can be tapped on the touch screen;
   - **Open:** the front and back doors swing clear, the entrance glass goes clear and passable, and
     flat A2's door opens. Nothing is left in the doorway to catch on;
   - **Close:** each goes back exactly as before, and blocks again;
   - she can walk both part B routes;
   - nothing else changes on her screen: the other homes' doors (townhomes 2 to 4, flats A1 and A3
     to A5), the balcony doors and the bike room still block her, and no other home's interior shows.
2. **The doors still block a non-owner:**
   - **In a Play:** the client requires the module and calls `allowed` four times: with another
     user id, with place 0, with a group creator type, and with the game's own values. Only true or
     false is printed, never an id. The first three are false; the last is true for the owner.
   - **Before opening:** the owner walks into each of the four doors first, and is stopped.
   - **In Studio's two-player test,** if a turn can have one: neither player is the owner, so
     neither gets a prompt, and both are stopped at all four doors.
   - **By reading the code:** a non-owner gets no prompt at all, so there's nothing to open.
3. **Nothing changes for anyone else:**
   - on the server, throughout the owner's walk, every door piece still collides, stands where it
     did, and keeps its look, tags and attributes. So every other screen, which takes the doors from
     the server, still has them shut;
   - by reading the code: it's a client piece only. There's no remote, no saved data and nothing on
     the Player. Nothing the owner does replicates, so every other screen keeps the doors shut and
     the blinds drawn;
   - no home is owned or visited;
   - the console shows no new errors or attribute warnings.
4. **The gate is limited to that place and the owner** (by reading the code):
   - the owner check compares the player with `game.CreatorId`, and only for a user-owned place;
   - no user id, name or other player's detail is written in the code or the docs;
   - outside Studio it's off in any place that isn't Grind Line Test, including the live game. When
     it can't tell, it stays off;
   - no client, chat command or DEV panel button can switch it on for anyone who isn't the owner,
     or anywhere outside Grind Line Test.
5. **Easy to remove:** it sits in one place, named as a test entry, and the pre-launch list says
   where. Taking it out leaves the doors exactly as they are today.

**Reported:** to Executive Development and Residential before the save. A failure goes to Julie
only if it can't be fixed in the turn.
