# Westbridge Enterprise Center (site 16)

**State:**
- **Concept: approved 2026-12-19** (pictures 28 and 29), with every decision below.
- **Name:** "Westbridge Enterprise Center", approved. It is in `Config/CareerCenters`
  (`WestbridgeEnterpriseCenter`, tier Advanced, status Planned).
- **Built in Studio** (2026-12-19, `tools/westbridge-build/EnterpriseCenter.luau`), waiting for the
  coordinated save and Julie's review. Where the builder differs from the pictures is in section
  10; what the checks found is in section 11.

Pictures (drawn by `tools/westbridge-plan/enterprise-center.luau`; run
`lune run tools/westbridge-plan/enterprise-center` from the repository root):
- [28: the concept](westbridge/28-enterprise-center-concept.svg). The south front seen from the
  forecourt, the view from Westbridge Bridge, the materials, and the budget.
- [29: the layout](westbridge/29-enterprise-center-layout.svg). The site plan with the boulevard's
  end and North Avenue, the ground floor, and the six desks.

## Your decisions (needed Sunday December 20)

| # | Decision | Recommendation | Julie's answer |
|---|---|---|---|
| 1 | **The name** | Keep "Westbridge Enterprise Center" | **Approved** as recommended (2026-12-19) |
| 2 | **The concept** (picture 28): a limestone podium, a glass tower between limestone fins, and a lantern crown with a bronze spire. 150 high with a spire to 190, the size the greybox approved | Approve | **Approved** as recommended (2026-12-19) |
| 3 | **A turning circle at the boulevard's end, 56 across** (picture 29, section 3). This changes the approved greybox: the boulevard now runs into the forecourt with nowhere for a car to turn. Checked on disk (2026-12-19): the game's van needs 54.6 to turn round, so the boulevard's kerbs flare out 4 each side over its last 16 studs. As first drawn, 48 across, the van ran 2.3 over the kerb | Approve | **Approved** (2026-12-19): the circle 56 across, as drawn since commit 9825c39 (Executive Development confirmed). The 48 first drawn is not built |
| 4 | **The hotel's west wall moves from x 60 to x 72** so the walk on the Center's east side is 17 wide like the west one. The hotel isn't designed yet; it keeps 113 of its 125 width | Approve | **Approved** (2026-12-19) |
| 5 | **Desk 4 overlaps site 25** (business services: registrar, business bank, co-working). Business Development has no session, so this is your call | Registration and licensing here, where `Config/CareerCenters` already puts them; site 25 keeps the business bank and co-working | **Approved** as recommended (2026-12-19) |

## 1. The idea

The Enterprise Center is the city's front door, and you see it straight ahead from the moment you
cross the bridge. It is about 880 studs away, on the boulevard's axis.

It is civic at the bottom, like Town Hall, and modern above, like Premier Automotive:
- a three-storey limestone podium the street can use;
- a glass tower between limestone fins;
- a lantern crown and a bronze spire, which make it the tallest building in Westbridge.

The lettering is Merriweather Bold, as on Town Hall, so Westbridge's civic buildings share one face.

## 2. The building

Footprint 110 × 65 (x −55 to 55, z −1,240 to −1,305). The front faces south, down the boulevard.
Heights are in studs above the forecourt.

| Part | Heights | What it is |
|---|---|---|
| Base course | 0–2 | Charcoal granite |
| Podium | 2–36 | Limestone, Town Hall's colour (214, 206, 190). 11 bays of 10 with piers between them |
| Entrance | 2–21 | The middle 3 bays are glass, with two sliding doors 8.4 wide. A bronze canopy at 13.6–15.2 |
| Frieze | 22–29 | WESTBRIDGE ENTERPRISE CENTER in bronze letters |
| Gallery windows and cornice | 29.6–36 | A row of windows, then the cornice |
| Tower | 36–130 | 70 × 45, set back. Blue-green glass (calm, not a mirror, like the water) between limestone fins at x ±5, ±15 and ±25. Corner piers, and bronze floor lines every 12 |
| Setback ledge | 130–132.5 | Limestone |
| Lantern crown | 132.5–150 | 50 × 30. Lantern glass between fins every 5, and a cornice at 148–150. It glows by its material, with no lights |
| Spire | 150–190 | A bronze base (150–156), a glowing drum (156–164), and a needle to 190 |

The materials are limestone, charcoal granite, dark bronze, blue-green glass, lantern glass, and
the forecourt paved with Bridge Square's warm pavers.

## 3. The site

**The turning circle.** It is centred at (0, −1,188), at the boulevard's end.
- The asphalt's outer radius is 28. The boulevard's kerbs (x ±24) flare out to ±28 between
  z −1,150 and −1,166, so the game's van can turn round (below). The circle's north edge stays at
  z −1,216, the forecourt's kerb.
- Its sidewalk flares the same way, from the boulevard's ±30 to radius 34.
- The island has radius 10, low beds, and a low limestone and bronze monument (16 × 2).
- Traffic comes in northbound on the east side, goes round anticlockwise seen from above, and
  leaves southbound on the west side.
- The bike lanes end at z −1,166, before the flare; the median ends at z −1,158.
- It is for cars and vans. Box trucks use North Avenue.

**Turning round, checked on disk** (`tools/westbridge-plan/enterprise-circle-check.luau`: each
vehicle's own size and steering, driven half way round at the lock that keeps it farthest from both
kerbs):

| Vehicle | Body's widest swing | Room to the outer kerb (28) | Inner wheel | Room to the island (10) |
|---|---|---|---|---|
| Sedan (planned, 16.0 × 6.2) | 23.9 | 4.1 | 14.1 | 4.1 |
| SUV (planned, 16.6 × 6.6) | 24.2 | 3.8 | 13.8 | 3.8 |
| Van (19.7 × 8.7) | 26.3 | 1.7 | 12.5 | 2.5 |
| Van as built (19.9 × 8.7) | 25.9 | 2.1 | 12.0 | 2.0 |

As first drawn (outer radius 24, centre z −1,192), the sedan kept 1.9 and the SUV 0.5, and the van
ran 2.3 over the kerb (1.9 as built). The van needs an outer radius of 27.3.

**Drop-off.** Cars stop at the forecourt kerb on the circle's north side. The two places either
side of the kerb ramp (x 0) are accessible.

**Deliveries.**
- Vans use a lay-by on North Avenue, 40 × 10 (x 9 to 49, z −1,319 to −1,309), with a taper at each
  end: 44 long at the west end (from x −35) and 6 at the east (to x 55, the building's corner). The
  game's van is 8.7 × 19.7. The van crosses the bike lane to pull in, and the bike lane keeps its
  line (dashed across the lay-by's mouth).
- **The tapers are a correction (checked on disk 2026-12-19,
  `tools/westbridge-plan/enterprise-layby-check.luau`).** As first drawn, with square ends, the van
  could not get in: at every lock its front tyres met the bay's west end. The check drives the van
  in from North Avenue's eastbound lane and out again, at every lock from 8% to 100%, and needs its
  tyres to stay on the asphalt (0.5 clear of each kerb) and its body clear of the building's back
  wall. The kerb is 0.6 high, so the body may pass over it, as a real van's does.

  | Lay-by | Pulling in | Pulling out |
  |---|---|---|
  | As first drawn, square ends | No fit, at any lock | 38% lock, tyres 1.04 clear, body 3.8 from the wall |
  | The shortest that fits: a 42 taper at the west, none at the east | 10% lock, tyres 0.58 clear, body 3.3 from the wall | — |
  | **As built: 44 at the west, 6 at the east** | **10% lock, tyres 0.58 clear, body 3.3 from the wall** | **26 to 28% lock, tyres 1.04 clear, body 3.8 from the wall** |

  Keeping the whole body behind the kerb fails for any taper up to 80: a van's front swings 1 to 2
  studs over the kerb as it straightens, as it does in a real lay-by. The 6 at the east end lets it
  pull out without a hard lock and ends at the building's corner.
- North Avenue's sidewalk is taken round behind the lay-by, 4 wide for its 40 studs, to the
  service door (x 27 to 33 on the back wall). The 9 studs behind the building are kept for this.
- The staff door (x −33 to −27) has its own short path out to the sidewalk.
- Box trucks don't come to the Center.

**Walks.** A 17-wide paved walk runs down each side from the forecourt to North Avenue:
- the west walk (x −72 to −55) takes 2 studs from site 16a's released land, now infill;
- the east walk (x 55 to 72) needs the hotel's wall moved (decision 4).

**The forecourt** is 120 × 25 (x −60 to 60, z −1,215 to −1,240), the greybox's size.
- Two limestone planters (x ±16 to ±32) and four benches.
- Two lamps that glow by their material, so they don't count against the lights.
- 12 bike racks at the east end of the front wall. Riders reach them from the boulevard's bike lanes.

**Planting.**
- Eight StoreMaples: four on the forecourt (x ±38 and ±50) and two beside each walk.
- The two planters get the lighter boxwood and grass, if it has been imported by December 22.
  Otherwise ParkGrassLow, with the boxwood added later.
- The island gets low beds.

## 4. Inside: one step-free working floor

Everything a player uses is on the ground floor. The upper floors are seen through the glass only,
as at WB Produce and Town Hall.

| Space | Where | What's there |
|---|---|---|
| Vestibule | x −14 to 14, z −1,240 to −1,248 | The two sliding doors |
| Atrium | x −24 to 24, z −1,248 to −1,290, three storeys high | The welcome desk, two lounges, and a hanging light sculpture. Galleries above on three sides are offices, closed for now |
| Lifts | x −14 to 14 at the back | Scenery: the doors don't open |
| West wing, **Careers and training** | x −55 to −24 | Desk 1 career guidance: three advisers' desks facing north, the advisers by the front glass. Desk 2: the certification counter along the west wall. Desk 3: a classroom for 12 facing the board, the instructor's desk at its east end. At the back, a stair to the closed gallery and a store |
| East wing, **Business services** | x 24 to 55 | Desk 4: a registration and licensing counter with two windows 10 apart. Desk 5 recruitment: a jobs board on the east wall and two interview booths. Desk 6 commercial contracts: the contracts desk facing the room's opening, a whiteboard, and a meeting table for 8. At the back, the service room, restrooms and a staff room |

Each room opens 10 wide onto the atrium.

**The six desks.** Gameplay confirmed on 2026-12-19 that the six desks as drawn are all Levels 14
and 20 need (`gameplay-enterprise-center-answer.md` in the shared notes):
- every player gets their own prompt, so nobody queues;
- courses count real jobs out in the city, so the classroom is scenery;
- Level 20's milestone happens on the phone, like Level 10's.

So there are no extra desks, no stage and no waiting area. The attributes are Gameplay's:

| Desk | Where the service point is | `Service` | Levels |
|---|---|---|---|
| 1 | One on each of the three advisers' desks | `CareerGuidance` | 14 |
| 2 | The certification counter | `SpecializedCertification` | 14 on |
| 3 | The instructor's desk | `AdvancedTraining` | 14 on |
| 4 | Window 1 / window 2 | `BusinessRegistration` / `Licensing` | 15 |
| 5 | The jobs board | `EmployeeRecruitment` | 16 |
| 6 | The contracts desk | `CommercialContracts` | 17, 19 |

**Each service point:**
- an invisible part named `ServicePoint` with `PlaceId = "EnterpriseCenter"` and its `Service`,
  as at Town Hall;
- no `JobType`;
- 8 wide and 6 high from the floor, on the public side of its counter;
- 8 studs of clear floor in front (the prompt shows within 8). Every clear floor reaches its room's
  opening onto the atrium.

Picture 29 shows them in blue, with the clear floor in pale blue.

CareerService only adds prompts to an open center's service points. The Center stays **Planned**
through January 8, so nothing appears on the desks. Gameplay opens it in config after you approve
Level 14.

**The interior rules:**
- doors at least 8 wide;
- the atrium and every opening at least 10 wide;
- ceilings at least 16;
- no stair on a working route (the one stair only leads to the closed gallery);
- every counter has a staff side.

**A free wall.** The atrium's north wall east of the lift lobby (19 studs) is kept clear of
furniture, in case you want a board of the city's Level 20 business owners later. Nothing is
proposed yet.

## 5. The budget (the Westbridge standard)

| Item | Limit | Plan |
|---|---|---|
| Parts | 2,000 | The tower shell is about 120: each glass face is one piece, and every fin, floor line and ledge is one piece running its full width or height. Detail goes on the ground floor |
| Lights | 16, none casting shadows | The atrium's sculpture 3, the two wings 6, the classroom 2, the meeting room 1, the restrooms 1, the canopy 2, the service door 1. The crown, the spire and the lamps glow by their material |
| Planting | 200,000 triangles (trees not counted) | About 105,000 |
| New generated meshes | — | None: the desks, chairs and boards come from the asset library |
| Fixed views (PerfViews) | — | Four new ones: the bridge, the town line, Market Street, and the forecourt |

It is the tallest building in Westbridge, and with streaming at 3,000 every phone loads it. That is
why the tower is a cheap shell and the detail stays inside on one floor. If your phone readings
after the next private publication come in high, the inside detail is cut first. The shape stays.

## 6. What it does

**On January 8** it is a landmark you can walk into: the atrium and the six desks, furnished. There
is no new gameplay, pay or XP. Once it's built it is added to Westbridge's Maps places, following
the rule in D1 that Downtown places are added as they're built.

**Later** it is the setting for Level 14 (courses and career guidance), Levels 15 to 19
(registration, licensing, recruitment, contracts) and Level 20 (the business milestone). Gameplay
opens it by changing its status in `Config/CareerCenters`.

## 7. Questions for other departments

| Who | Question | By | If not answered |
|---|---|---|---|
| Gameplay | What Level 14's career guidance and Level 20's milestone need inside: more desks, a stage, a waiting area? | **Answered Dec 19** | The six desks as drawn, with the attributes and clear floor in section 4 |
| Transportation & Logistics | The sizes of the new sedan and SUV, for the turning check (the van's 8.7 × 19.7 is known) | **Answered** (VEHICLE_LIBRARY.md section 16) | Rechecked 2026-12-19 with the measured cars: round the built circle (28) the sedan (15.6 × 6.4) clears the kerb by 4.0 and the island by 3.9, the SUV (15.8 × 7.3) both by 3.5 |
| Department 12 | The Center added to Westbridge's Maps places once it's built | after Dec 23 | — |

## 8. The checks

**Before building (on disk):**
- the car, SUV and van turning round the circle against its 28 outer and 10 island radii (done
  2026-12-19, section 3; the first drawing's 24 was too tight for the van);
- the van pulling into and out of the lay-by (done 2026-12-19, section 3: square ends didn't let it in,
  so the lay-by has tapers);
- the step-free route from the drop-off to every desk;
- the view from the bridge.

**After building (in Studio, then a short measuring playtest):**
- the part, light and planting counts against section 5;
- the four new fixed views;
- driving round the circle and walking every desk;
- every service point's attributes listed (`PlaceId`, `Service`, no `JobType`), its 8 × 6 size,
  and its 8 studs of clear floor;
- nothing left of the greybox's site 16 block.

## 9. The build plan

- **Builder:** `tools/westbridge-build/EnterpriseCenter.luau`. Like the other builders it checks
  the place id (Grind Line Test only). It joins the `WestbridgeKit` modules.
- **Where:**
  - the building and forecourt in `Workspace.Westbridge.Downtown.EnterpriseCenter`, a new
    Downtown folder;
  - the circle and the lay-by in `Workspace.Westbridge.Streets`.
- **What it replaces:** the greybox's site 16 block, its forecourt, about the boulevard's last 55
  studs, and that stretch of North Avenue's sidewalk. These are moved to `ServerStorage.GreyboxReplaced`,
  not deleted, as with the earlier builds.
- **Studio slots** (confirmed by Executive Development in `next-coordinated-save.md`):
  - **Tuesday December 22, after D1 in the morning:** the shell, the forecourt, the circle and
    the lay-by.
  - **Wednesday December 23, after Gameplay's markers:** the inside, the planting, the lights and
    the fixed views. The short measuring playtest comes last in the day.
  - **Saturday December 26:** corrections after your review.
- **Each day:** the builder and its checksum go under "Next save" for Executive Development, and
  the files are committed with explicit paths only.
- **Not in this build:**
  - the upper floors' insides, the galleries and working lifts;
  - staff at the desks;
  - the office towers, the hotel and the infill around it (January 9 on).

## 10. As built: where the builder differs from the pictures

Small changes made while writing the builder, so the rules in section 4 hold and the pieces fit:
- **The vestibule** is x −14 to 14 (drawn ±12), so its side walls stand behind the piers and clear
  the doors. Its ceiling is at 16 (the rule), with the atrium's clerestory above it at 17 to 21.
- **The two sliding doors** are 8.4 wide each (the rule is 8): slimmer bronze frames.
- **The lounges** stand at x ±15 (drawn ±18), so the openings into the wings stay clear.
- **The classroom's opening** is centred at z −1,284.5, the middle of its wall.
- **The back doors** are centred in their bays: the staff door x −33 to −27, the service door
  x 27 to 33 (drawn a stud to the side of each).
- **Recruitment's service point** stands on the jobs board's face (x 53.1 to 53.7), as the board
  is on the east wall.
- **The atrium's plants** keep off the free wall: two by the south wall, two between the side
  openings.
- **The galleries** are scenery, seen from the atrium: their slab, glass balustrade and office
  fronts. Nothing up there can be reached.
- **Lights: 15**, none casting shadows. The restrooms are closed, so they don't get the one planned.
- **The training annex's greybox (site 16a)** is trimmed to x −72 with its training yard, clear of
  the west walk. Its covered link to the Center (x −70 to −55) stood across the walk and is moved to
  `ServerStorage.GreyboxReplaced/Downtown`, not deleted. When the annex is designed, its link can
  cross the walk as a canopy.
- **The boulevard's builder** (`Entrance.luau`) now stops its asphalt at z −1,150 and its bike lanes
  and edge lines at −1,166, so rebuilding the boulevard keeps the circle's flare.
- **The interview booths** stand against recruitment's north wall (z −1,275.8 to −1,269.8), so the
  way in from the opening past their open fronts is 7.6 wide. With them 1.8 further south, as first
  written, the walking survey measured 5.4.
- **The accessible-parking signs** face the drop-off bays (the library sign's lettering is on the
  side its pivot faces away from).

## 11. Built in Studio: what the checks found (2026-12-19)

- **Counts:** 976 parts (budget 2,000), 128 of them library meshes; 15 lights (16 allowed), none
  casting shadows. By section: building 343, inside 375, forecourt and walks 105, circle 119,
  lay-by 34.
- **Service points:** all nine, 8 wide and 6 high, `PlaceId` "EnterpriseCenter" and their
  `Service`, no `JobType`; no prompts appear (the Center stays Planned).
- **Greybox:** site 16 and its forecourt are in `ServerStorage.GreyboxReplaced/Downtown`, with the
  annex's link. The hotel's block is trimmed to x 72, the annex's to −72.
- **Walking (the survey, from the top of the kerb ramp):** every desk and the welcome desk is
  reachable step-free. The narrowest place on each route is 6.0, at the turn through the 10-wide
  openings off the atrium, between the lounge sofas and the walls; to the welcome desk 6.8, at the
  entrance doors. In the playtest a player walked from the forecourt through the doors to the
  registration counter.
- **Views:** the four fixed views are taken. From the town line and Market Street the tower, its
  lantern crown and the spire close the end of the boulevard. From the bridge the crown and spire
  rise over the boulevard's first median tree, which hides the tower's lower half. (The Edit
  viewport draws at its lowest quality and leaves distant parts out; the far views were taken in
  the playtest.)
- **Frame rate:** Studio was throttled during the playtest (8 fps looking at the empty sky), so no
  absolute figure was taken. On the Center's forecourt and at the registration counter it was no
  lower than at the empty sky (10–11 fps).
- **Not checked yet:** driving round the circle and into the lay-by in the game (the on-disk turning
  checks in section 3 stand).

## 12. Window washing later (2026-12-22): what the tower offers

Julie (2026-12-22): "as we level up i want to be able to wash all the windows 2 stories to sky
scrapers". T&L's proposal for her decision (tl-window-access-equipment-2026-12-22): the tower's
glass is washed from a cradle 8 wide, hung from a roof unit on rails round the roof's edge, stopping
2.5 off the glass. The podium (36 high) is washed from the cradle or from T&L's tracked lift. Nothing
is built until Julie decides. Measured from the builder (`tools/westbridge-build/EnterpriseCenter.luau`):

**What already suits it:**
- **Proud parts:** the fins stand 1.0 proud of the glass and the setback ledge 1.5. Both are inside
  the cradle's 2.5 stand-off, so the cradle passes clear of them.
- **The podium roof:** between the tower and the podium's edge it's 10 deep front and back and 20 at
  the ends. It's a plain roof, so there's room for the cradle to pass in over it.
- **The tower roof:** the ring round the crown (at 132.5) is 7 to 10 wide. There's room for the roof
  rail, and for the roof bay at an end (10 wide).

**Settled with T&L (2026-12-22):**
- The fins are 10 apart, 8.4 clear between them, and the bays are 7 to 11.25 wide. So T&L took an
  8-wide cradle, one bay a drop: 7 drops on each long face and 4 on each short one, 22 in all.
- The ropes keep the cradle in line, not the fins.
- The jib runs out up to 25 to clear the podium's edge.
- **The crown is left out at first.** Washing it would need a small second unit on its roof and a
  parapet round the 132.5 ring, where the worker would step out. That's an option for Julie, not
  planned.

**Still to add once Julie decides:**
- the roof rail and the roof bay;
- a landing pad at each drop's foot on the forecourt, clear of the beds and benches.
