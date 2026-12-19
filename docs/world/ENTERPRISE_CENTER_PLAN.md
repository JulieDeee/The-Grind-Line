# Westbridge Enterprise Center (site 16)

**State:**
- **Concept: for your approval, December 20** (pictures 28 and 29). Nothing is built. The greybox's
  block (approved 2026-12-15) still stands at the head of the boulevard.
- **Name:** "Westbridge Enterprise Center" is still provisional in `Config/CareerCenters`
  (`WestbridgeEnterpriseCenter`, tier Advanced, status Planned).
- **Building:** Tuesday December 22 and Wednesday December 23 in Grind Line Test, if Studio slots
  are confirmed. Corrections Saturday December 26, after your review.

Pictures (drawn by `tools/westbridge-plan/enterprise-center.luau`; run
`lune run tools/westbridge-plan/enterprise-center` from the repository root):
- [28: the concept](westbridge/28-enterprise-center-concept.svg). The south front seen from the
  forecourt, the view from Westbridge Bridge, the materials, and the budget.
- [29: the layout](westbridge/29-enterprise-center-layout.svg). The site plan with the boulevard's
  end and North Avenue, the ground floor, and the six desks.

## Your decisions (needed Sunday December 20)

| # | Decision | Recommendation |
|---|---|---|
| 1 | **The name** | Keep "Westbridge Enterprise Center" |
| 2 | **The concept** (picture 28): a limestone podium, a glass tower between limestone fins, and a lantern crown with a bronze spire. 150 high with a spire to 190, the size the greybox approved | Approve |
| 3 | **A turning circle at the boulevard's end** (picture 29, section 3). This changes the approved greybox: the boulevard now runs into the forecourt with nowhere for a car to turn | Approve |
| 4 | **The hotel's west wall moves from x 60 to x 72** so the walk on the Center's east side is 17 wide like the west one. The hotel isn't designed yet; it keeps 113 of its 125 width | Approve |
| 5 | **Desk 4 overlaps site 25** (business services: registrar, business bank, co-working). Business Development has no session, so this is your call | Registration and licensing here, where `Config/CareerCenters` already puts them; site 25 keeps the business bank and co-working |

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
| Entrance | 2–21 | The middle 3 bays are glass, with two 8-wide sliding doors. A bronze canopy at 13.6–15.2 |
| Frieze | 22–29 | WESTBRIDGE ENTERPRISE CENTER in bronze letters |
| Gallery windows and cornice | 29.6–36 | A row of windows, then the cornice |
| Tower | 36–130 | 70 × 45, set back. Blue-green glass (calm, not a mirror, like the water) between limestone fins at x ±5, ±15 and ±25. Corner piers, and bronze floor lines every 12 |
| Setback ledge | 130–132.5 | Limestone |
| Lantern crown | 132.5–150 | 50 × 30. Lantern glass between fins every 5, and a cornice at 148–150. It glows by its material, with no lights |
| Spire | 150–190 | A bronze base (150–156), a glowing drum (156–164), and a needle to 190 |

The materials are limestone, charcoal granite, dark bronze, blue-green glass, lantern glass, and
the forecourt paved with Bridge Square's warm pavers.

## 3. The site

**The turning circle.** It is centred at (0, −1,192), in the boulevard's last 48 studs.
- The asphalt's outer radius is 24, the boulevard's half width, so the circle is as wide as the
  boulevard and its kerbs don't move.
- Its sidewalk runs to radius 30, the line of the boulevard's own sidewalks.
- The island has radius 10, low beds, and a low limestone and bronze monument (16 × 2).
- Traffic comes in northbound on the east side, goes round anticlockwise seen from above, and
  leaves southbound on the west side.
- The median now ends at z −1,166.
- It is for cars and vans. Box trucks use North Avenue.

**Drop-off.** Cars stop at the forecourt kerb on the circle's north side. The two places either
side of the kerb ramp (x 0) are accessible.

**Deliveries.**
- Vans use a lay-by on North Avenue, 40 × 10 (x 9 to 49, z −1,319 to −1,309). The game's van is
  8.7 × 19.7. The van crosses the bike lane to pull in, and the bike lane keeps its line.
- North Avenue's sidewalk is taken round behind the lay-by, 4 wide for its 40 studs, to the
  service door (x 26 to 32 on the back wall). The 9 studs behind the building are kept for this.
- The staff door (x −34 to −28) has its own short path out to the sidewalk.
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
| Vestibule | x −12 to 12, z −1,240 to −1,248 | The two sliding doors |
| Atrium | x −24 to 24, z −1,248 to −1,290, three storeys high | The welcome desk, two lounges, and a hanging light sculpture. Galleries above on three sides are offices, closed for now |
| Lifts | x −14 to 14 at the back | Scenery: the doors don't open |
| West wing, **Careers and training** | x −55 to −24 | Desk 1 career guidance (three advisers' desks), desk 2 the certification counter, desk 3 a classroom for 12. At the back, a stair to the closed gallery and a store |
| East wing, **Business services** | x 24 to 55 | Desk 4 a two-window registration and licensing counter. Desk 5 recruitment: a jobs board and two interview booths. Desk 6 commercial contracts: the contracts desk, a whiteboard, and a meeting room for 8. At the back, the service room, restrooms and a staff room |

Each room opens 10 wide onto the atrium.

**The six desks** come from `Config/CareerCenters`:

| Desk | Service (`offers`) | Levels |
|---|---|---|
| 1 | Career guidance | 14 |
| 2 | Specialized certifications | 14 on |
| 3 | Advanced training | 14 on |
| 4 | Business registration and licensing | 15 |
| 5 | Employee recruitment | 16 |
| 6 | Commercial contracts | 17, 19 |

Each desk is a part named `ServicePoint` with `PlaceId` and `Service` attributes, as at Town Hall.
CareerService only adds prompts to an open center's service points. The Center stays **Planned**,
so nothing appears on the desks until Gameplay opens it.

**The interior rules:**
- doors at least 8 wide;
- the atrium and every opening at least 10 wide;
- ceilings at least 16;
- no stair on a working route (the one stair only leads to the closed gallery);
- every counter has a staff side.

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
| Gameplay | What Level 14's career guidance and Level 20's milestone need inside: more desks, a stage, a waiting area? | Dec 21 | The six desks as drawn, with the atrium kept clear |
| Transportation & Logistics | The sizes of the new sedan and SUV, for the turning check (the van's 8.7 × 19.7 is known) | Dec 21 | The check uses planning sizes for the car and SUV |
| Department 12 | The Center added to Westbridge's Maps places once it's built | after Dec 23 | — |

## 8. The checks

**Before building (on disk):**
- the car, SUV and van turning round the circle against its 24 outer and 10 island radii;
- the van pulling into and out of the lay-by;
- the step-free route from the drop-off to every desk;
- the view from the bridge.

**After building (in Studio, then a short measuring playtest):**
- the part, light and planting counts against section 5;
- the four new fixed views;
- driving round the circle and walking every desk;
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
- **Studio slots** (booked in `next-coordinated-save.md`; Executive Development confirms the order):
  - **Tuesday December 22:** the shell, the forecourt, the circle and the lay-by.
  - **Wednesday December 23:** the inside, the planting, the lights and the fixed views. Then one
    short measuring playtest.
  - **Saturday December 26:** corrections after your review.
- **Each day:** the builder and its checksum go under "Next save" for Executive Development, and
  the files are committed with explicit paths only.
- **Not in this build:**
  - the upper floors' insides, the galleries and working lifts;
  - staff at the desks;
  - the office towers, the hotel and the infill around it (January 9 on).
