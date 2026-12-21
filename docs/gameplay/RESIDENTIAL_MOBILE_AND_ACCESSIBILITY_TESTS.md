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

What Residential built in slot 12g (2026-12-20):
- **north townhomes 1 to 4,** joined;
- **apartment block A,** five flats, stairs only.

Residential confirms before the first turn that this is what's in Studio's place.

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
  - **Watch this one:** townhome 1 measured 548 parts on 2026-12-19, against about 250 each in the
    plan. Sixteen at that size would be about 8,800.
  - S1's projection decides it. If it goes over, the plan's own fallbacks apply, in its order, and
    that goes to Executive Development as a real blocker.

**On Julie's phone** (the only step that needs her):
- **When:** once a build with the homes is published to Grind Line Test, in her next private
  playtest, before the other 12 townhomes are copied.
- **What:** the spots of the 2026-12-19 method, as one short checklist from Executive Development:
  the courtyard, Market Street, the apartments' courtyard and the Loop view, then a ride to the
  Boulevard and back.
- **Good:**
  - 30 frames a second or better at every spot, and no clear drop from her last reading there;
  - memory settles when she comes back;
  - nothing pops in close by.
- **Real two-thumb movement:** she walks townhome 1 and flat A2 once (section 2.3).

## 2. Accessibility (Julie's list)

**The routes** are Residential's 6.9-tall test of slot 12g:
- **Townhome 1:** in at the front door, along the hall, into the living room and the WC, up and down
  both stairs on every floor, into Bedroom 2, the main bedroom and the en-suite, then out at the
  glazed back door onto the terrace.
- **Flat A2:** in at block A's entrance, through the lobby, up the stairs to the flat door, into each
  room and the bathroom.
- **Townhomes 2 to 4:** the front door and the first stair. They're the same plan, so this checks that
  the copies match.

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
| 2.3 | **Phone navigation** | **In Studio:** the iPhone 7 and iPhone 17 Pro emulators, with the touch thumbstick only (no keyboard), through every route. Tap the phone button inside, and use any prompt (doors, furniture spots) from the touch screen. **On Julie's phone:** one walk of townhome 1 and flat A2 (section 1). | Every route can be walked with the thumbstick, every prompt can be tapped, and the phone opens and closes inside. Julie reports only problems. |
| 2.4 | **The camera on stairs and in small rooms** | Up and down every flight, turning at each landing, then into the WC, the en-suite, the laundry closet and the halls. On both phone sizes, at the default zoom and fully zoomed out. The camera's position is logged against the home's walls each frame. The occlusion mode is recorded. | The camera never stops inside a wall or **inside a neighbour's home**: interiors are private to their owner and guests (Julie, 2026-12-19). The character stays in view, or the camera goes cleanly to first person. No shaking back and forth at a landing. |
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
| On the phone | Julie | about 10 minutes, in a playtest she's already doing | Section 1's spots and the walk in 2.3 |

- **The order:** R-QA1 and R-QA2 as soon as there's a turn: today's homes are already built. R-QA3 and
  R-QA4 when those pieces arrive.
- **The other 12 townhomes go ahead when:** R-QA1 to R-QA4 pass, the flower pass is done, and
  Julie's phone check passes. Her list puts "Physical mobile device navigation" before the copies.
- **So townhomes 1 to 4 and block A have to reach a published Grind Line Test build first.** That
  build is Executive Development's: the save, and her publication. Her phone check then rides on the
  next private playtest she does.

**Reported:**
- each turn's results go to Executive Development and Residential, in QA's notes and here;
- Julie hears only a failed test or a real blocker.
