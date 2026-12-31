# First Westbridge Bank and Doggie Daycare: the two insides, furnished

*Interior Design, 2026-12-31. Planning only: nothing is built, generated or uploaded.*

Julie approved both places as drawn on 2026-12-31 (APPROVALS_2026-12-31.md, item 8; picture 49; DOWNTOWN_SITES_17_18_22.md 2.2 and 2.3). This plan furnishes the two insides so World can build them. It gives every piece's place in world studs, says whether each piece exists, can be built from parts or would have to be generated, and checks the walking rules, the same ones as Restaurant Row, plus three of their own: the queue posts are walk-through because the banking hall is swept, every dog bowl has 3 clear before it, and the courier's 3-wide door has its clear spot just outside.

- **Picture 52:** `westbridge/52-bank-and-daycare-interiors.svg` (both places from above, drawn to size, with every piece numbered as in the lists below; the yard and the car park as picture 49 has them).
- **The plan and its checks:** `tools/westbridge-plan/bank-daycare-interiors.luau`. Run `lune run tools/westbridge-plan/bank-daycare-interiors` from the repo folder. It checks every rule below, prints the piece lists and redraws picture 52. If World's builder moves a wall or a model needs a bigger place, change the numbers there and run it again.
- **New pieces:** five, all among the nine Julie said yes to on 2026-12-31 (APPROVALS item 10): the cash machine, the round strongroom door, the low open kennel, the round dog bed in two sizes, and the agility tunnel (in the yard). World generates them, and Julie sees each before it stays. Nothing else here is new.
- **Waiting for Julie's pictures:** the dog bowls. `DogWaterBowl` exists only as a hidden Candidate, so the bowls' places are kept, and they stand only after Julie has seen them (item 8: "the dog bowls (Julie sees pictures first)").

## The two places at a glance

| | First Westbridge Bank | Doggie Daycare |
|---|---|---|
| Its feel | the civic banking hall: limestone, bronze and dark wood, as Town Hall | the bright dog house: white brick, sage and timber, rubber floors for paws |
| Rooms | the banking hall with its lobby, three teller windows, two advisers' glass offices, the strongroom (shut), the cash room, the back office, the staff room and a washroom | reception, the big play room on the street, the nap room, the small dogs' room, grooming and the bath, the staff room and a washroom |
| Seats for customers | 6 (2 on the waiting bench, 2 in each adviser's office) | 2 (the owners' bench) |
| Lights | 13 | 11 |
| Floor | pale limestone tiles, RGB 222,214,196 (lightness 86), swept: 811 studs² reached by 5-wide ways | reception pale oak-look vinyl (79); the dogs' rooms pale sage rubber (76); grooming pale grey tiles (82). No inside floor is on a sweeping job, but all are kept as light as a swept floor |
| New pieces it uses (Julie's yes, item 10) | the round strongroom door, the cash machine | the low open kennel (4), the round dog bed (3 large, 3 small); the agility tunnel in the yard |
| Where the pieces come from | 19 in the library, 15 from parts, 2 new | 6 in the library, 10 from parts, 10 new (two kinds), 4 bowls waiting for pictures |

## What was checked (all pass)

| Rule | How the script checks it | Result |
|---|---|---|
| Aisles of 6 for customers | A 6 × 6 square slides from inside the front door, kept clear of every counter, chair zone, queue post, counter flap and staff area. It must come within 2 of everything a customer goes to. | Bank: all three teller windows, the queue's open end, the waiting bench, the writing desk and both advisers' doors. Daycare: the reception counter, the treat shelf and the owners' bench |
| Into the advisers' offices | A 4 × 4 square from inside each office's door reaches the customers' chairs, without passing through any chair | Both offices |
| 4 behind counters and in the back rooms | A 4 × 4 square slides from the back door with the counter flaps and the staff door open. It must reach all the floor behind the counters and in the back rooms, and come within 1 of every kennel, bed, bath and table staff work at. | All reached in both; all 13 of the daycare's kennels, beds, bath, grooming table and toy box |
| Doors 4 wide, 5 clear | Every door a job or a customer uses is 4 wide or more (the courier's door stays 3, the wall ends there). Each has a clear area 5 deep and the door's width plus 1 each side, on both sides of inside doors. No piece stands in any of them. | No piece in any clear area |
| A clear 6 × 3 inside each back door | The 6 × 3 and the door's clear area lie in one room | Bank: the cash room, inside the courier's door. Daycare: the staff room, inside the staff door |
| The courier's clear spot | A 5 × 5 hand-over spot just outside the 3-wide door, meeting it across its whole width, on the car park's end, clear of the stalls, the drop-off space, the delivery bay and the drive. (The car park is as Julie approved it on 2026-12-31, APPROVALS item 15: vans back in from Commerce Way, so there's no turning space.) | Yes: x −99 to −94, z −706 to −701 |
| No way to the counter behind it | The shortest way from the front door to everything a customer goes to, for a walker narrower than the flaps, with the flaps open. None may pass behind a counter. | None does |
| The swept hall, queue posts walk-through | A 5 × 5 square sweeps the banking hall with the chairs and queue posts walk-through; it must reach every bit of the hall, and all the floor under the queue posts | The whole hall, and all 32 studs² under the posts |
| 3 clear before each dog bowl | A clear 3 deep in front of each bowl, the bowl's width plus 0.6 each side (a bowl in a corner keeps its 3 in front whole; its side margin ends at the wall), free of every piece and wall, and the 4-wide walk reaching it | All four inside and both in the yard |
| Floors no darker than about RGB 145 | Lightness of each floor's darkest tile | Bank 72 to 92 (the swept hall 86); daycare 76 to 92 |
| Washrooms | A 5 × 5 clear square in each | Yes in both |
| Under 16 lights | Counted per place, none casting shadows | 13 and 11 |

To prove the checks catch mistakes, a test copy with the queue posts made solid, a dog bed pushed into the small dogs' door and the hand-over spot moved into a parking stall fails all three, as it should.

## Each place's own look

### First Westbridge Bank: the civic banking hall

- **Walls and floor:** pale limestone-look walls with a honey band at the floor, as Town Hall's hall; pale limestone tiles. The four tall arched windows light the hall from the street.
- **The lobby:** inside the bronze doors, a lobby with glass sides and glass inner doors held open, the bank's name and a clock over them.
- **The teller counter:** Town Hall's counter copied: a limestone-look front, a dark wood top, glass screens with a speaking grille and a pass tray at each of the three windows, the window numbers over them. Behind the tellers, seen over their heads, the round steel strongroom door, shut.
- **The queue:** one lane of bronze-coloured posts with a navy belt, from inside the lobby to a WAIT HERE stand, then open floor along the counter. The posts and belt are walk-through, so the sweeper goes straight through.
- **Waiting:** a bench under the west windows; a writing desk for forms under the next window; a leaflet rack in the corner by the cash machine.
- **The advisers' glass offices:** two, along the east side. In each, a dark wood desk with a screen and a desk clock, two chairs for customers, the adviser's chair, a plant by the glass and a framed print.
- **Lights:** Town Hall's pendants over the hall, a lantern in the lobby, pendants over the teller line.
- **Behind:** the cash room (the courier's parcel comes in here: a deposit safe and a cash trolley), the strongroom (shut, never entered), the back office (two desks, the copier, a binder shelf), the staff room (a table for two, a kitchenette) and the washroom.

### Doggie Daycare: the bright dog house

- **Walls and floor:** white painted brick, as outside; pale sage rubber floors where the dogs are (soft for paws, mopped), pale oak-look vinyl in reception.
- **Reception:** a timber counter with a sage top facing the front door, the till on it and the day's board over it; a shelf of treats and leads for sale; a bench for owners. Staff stand behind the counter, where the play room's gate and the door to grooming are, so dogs and staff never cross where owners stand.
- **The big play room:** the street side, behind the long low steel windows, kept open so people passing see the dogs play. Three large round beds in its corners, a timber toy box and two water bowls. Its back-west corner leads to the yard door, with the leads on hooks and a towel shelf beside it.
- **The nap room:** four low open kennels in a row, a water bowl, the light dimmed.
- **The small dogs' room:** three small round beds and a water bowl.
- **Grooming and the bath:** a raised white bath with steps and a hose, the grooming table with its arm and dryer, a wall shelf of shampoos and towels.
- **Behind:** the staff room (the kitchenette, lockers, coat hooks and the dogs' day sheets) with the staff door to the delivery bay, and the washroom.
- **Lights:** wide pendants out of the dogs' reach.

## Changes from World's drawn rooms

Each change keeps the rooms 2.2 and 2.3 list, and each is there so a rule holds.

**The bank**

1. **The lobby** is 10.3 wide inside (its glass sides at x −75 to −74.7 and −64.3 to −64; drawn −76 to −63), so a 6-wide way passes between it and the advisers' glass (6.55 there).
2. **The advisers' offices** run from the glass front at x −57.45 to the east wall: office 1 from z −734.95 to −726.15, office 2 from −725.85 to −717.05, each 11.15 × 8.8. The corner north of them (drawn as the advisers') stays part of the hall. It's 5.75 deep, so the sweeper's 5-wide way gets in, and the cash machine's cupboard stands there.
3. **The teller counter's** front is at z −718, with the tellers' side behind it to the back rooms' wall at −711.15. That leaves 4.45 behind the counter (4 where the strongroom door stands out).
4. **The back:** a cash room takes the west end (x −93 to −85.15), so the courier's door opens into a room staff use, not into the strongroom. The strongroom is x −84.85 to −75.15, shut and never entered, its round door seen from the hall over the counter. The back office is x −74.85 to −57.45.
5. **Staff come in** by a locked staff door at the east end of the teller line (x −66 to −62) as well as by the courier's door.

**The daycare**

1. **The yard door:** picture 49's two gates stand at x −183 to −177, behind the room drawn for small dogs. So the big play room takes the back-west corner too (x −185 to −175.15, down to the yard door), and dogs never go through another room to reach the yard.
2. **The nap room and the small dogs' room** sit side by side in the back row (x −174.85 to −167.1 and −166.8 to −160.15), each opening off the play room.
3. **Reception** is z −741 to −733.15, with the staff side behind the counter (x −159.85 to −152). Its counter flap is 4 wide, so the floor behind it is reached at 4 wide.
4. **The washroom** is in the staff room's north-west corner (5.55 × 7.7), so the staff door's clear area stays whole.
5. **Grooming and the staff room** are as drawn, with a door between them, so staff go from the staff door to the dogs without crossing reception.

## The piece lists

Positions are world studs (x east, z north as −). "Centre" is the middle of each piece's place, and "size" is the place along x by along z. Library models are centred in their place. "Faces" is where the piece's front looks. "Have" is in the shared library, the home catalog or a builder already. "Parts" is built from parts in a builder. **New** is generated by World (all five kinds are among the nine Julie said yes to, item 10). *Pictures first* is a Candidate waiting for Julie. A "-" size is a piece on a counter, wall or ceiling, or outside.

### First Westbridge Bank

| # | Piece | Centre (x, z) | Size | Faces | From | Status |
|---|---|---|---|---|---|---|
| B1 | the teller counter (Town Hall's, copied: limestone-look front, dark wood top) | -77, -716.8 | 18 × 2.4 | the street (north) | Town Hall's counter (TownHall.luau, copied) | parts |
| B2 | glass screens over the counter, a speaking grille and a pass tray at each window | -77, -716.8 | - | the street (north) | Town Hall's screens (named Screen, not Glass: nobody washes them) | parts |
| B3 | window numbers 1, 2, 3 over the screens | -77, -717.05 | - | the street (north) | parts (Merriweather, as the frieze) | parts |
| B4 | a screen at each window, on the tellers' side | -77, -716.1 | - | the back (south) | DeskComputer ×3 | have |
| B5 | queue posts and belts (one lane, walk-through), the WAIT HERE stand at its end | -78, -729 | 4 × 8 | the back (south) | parts: bronze-coloured posts, a navy belt | parts |
| B6 | the waiting bench, under the west windows | -92.2, -733 | 1.6 × 4.4 | east | Bench | have |
| B7 | the writing desk for forms and pens, under the window | -77.85, -740.25 | 5.7 × 1.5 | the back (south) | parts (dark wood, a leaflet rack on it) | parts |
| B8 | the round strongroom door, shut, seen over the counter | -80, -711.38 | 7 × 0.45 | the street (north) | the round steel vault door (Julie's yes, item 10) | **new** |
| B9 | pendants over the hall (3) and the lobby's lantern | - | - | - | Town Hall's pendant (TownHall.luau) ×3; Lantern | have |
| B10 | the cash machine, in the boulevard wall (outside) | -45.5, -738.5 | - | east | the cash machine without a bank's name (Julie's yes, item 10) | **new** |
| B11 | the cash machine's back, in a panelled cupboard | -47.25, -738.12 | 2.5 × 5.75 | west | parts (limestone-look panels, a locked door) | parts |
| B12 | the bank's name and a clock over the lobby's inner doors | -69.5, -735.7 | - | the back (south) | UrbanLivingTableClock (the wall face); the name in parts | have |
| B13 | a leaflet rack on the corner's wall | -54.5, -740.85 | - | the back (south) | parts | parts |
| B14 | the tellers' chairs (3) | -77, -714.1 | 16 × 3 | the street (north) | CateringConferenceChair ×3 | have |
| B15 | a plant in the hall's corner, by the teller line | -92.3, -718.85 | 1.4 × 1.4 | - | HousePlant | have |
| B16 | the deposit safe and the cash trolley | -86.53, -703.75 | 2.75 × 1.5 | the street (north) | parts (steel-grey, not Metal) | parts |
| B17 | a wall shelf of sealed bags and the courier's log book | -92.1, -710.92 | - | the back (south) | parts; OfficeBinderRow | parts |
| B18 | desk with two screens | -72.35, -704.4 | 5 × 2.8 | the street (north) | Enterprise Center's desk; DeskComputerDual | parts |
| B19 | desk with one screen | -67.35, -704.4 | 5 × 2.8 | the street (north) | Enterprise Center's desk; DeskComputer | parts |
| B20 | the copier | -63.35, -704.3 | 3 × 2.6 | the street (north) | OfficeCopier | have |
| B21 | binder shelf: binders, paper and document boxes | -71.85, -710.35 | 6 × 1 | the back (south) | parts; OfficeBinderRow, OfficeReamStack, DocumentBox | parts |
| B22 | office 1: two chairs for customers | -48.5, -733.45 | 5 × 3 | the back (south) | CateringConferenceChair ×2 | have |
| B23 | office 1: the adviser's desk, a screen and the desk clock | -48.5, -730.55 | 5 × 2.8 | the street (north) | Enterprise Center's desk; DeskComputer, UrbanLivingTableClock | parts |
| B24 | office 1: the adviser's chair | -48.5, -727.65 | 5 × 3 | the street (north) | CateringConferenceChair | have |
| B25 | office 1: a plant by the glass | -56.45, -734.25 | 1.4 × 1.4 | - | HousePlant | have |
| B26 | office 1: a framed print | -49, -734.98 | - | the back (south) | UrbanLivingSkylinePrint | have |
| B27 | office 2: two chairs for customers | -48.5, -724.35 | 5 × 3 | the back (south) | CateringConferenceChair ×2 | have |
| B28 | office 2: the adviser's desk, a screen and the desk clock | -48.5, -721.45 | 5 × 2.8 | the street (north) | Enterprise Center's desk; DeskComputer, UrbanLivingTableClock | parts |
| B29 | office 2: the adviser's chair | -48.5, -718.55 | 5 × 3 | the street (north) | CateringConferenceChair | have |
| B30 | office 2: a plant by the glass | -56.45, -717.75 | 1.4 × 1.4 | - | HousePlant | have |
| B31 | office 2: a framed print | -49, -725.83 | - | the back (south) | UrbanLivingSkylinePrint | have |
| B32 | staff table for two, against the wall | -47.25, -714.55 | 2.5 × 4.4 | west | BreakroomTable | have |
| B33 | kitchenette: the fridge under, the microwave, brewer and a sink on it | -47.25, -710.67 | 2.5 × 3.35 | west | CateringMiniFridge, CateringMicrowave, TCCoffeeBrewer; the counter and sink from parts | have |
| B34 | coat hooks and a notice board | -57.08, -710.75 | - | east | parts | parts |
| B35 | toilet, grab bars | -47.2, -704.3 | 2.4 × 2.6 | the street (north) | SawyerToilet, GrabBar | have |
| B36 | vanity and mirror | -50.1, -704.02 | 3 × 2.05 | the street (north) | SawyerVanity | have |

### Doggie Daycare

| # | Piece | Centre (x, z) | Size | Faces | From | Status |
|---|---|---|---|---|---|---|
| D1 | the reception counter (timber front, sage top), facing the door | -153.2, -739.08 | 2.4 × 3.85 | east | the shop counter (MainStreet's), in sage and timber | have |
| D2 | the counter flap (a half door, 4 wide) | -152.15, -735.15 | 0.3 × 4 | - | parts | parts |
| D3 | till | -153.05, -738.2 | - | west | TCPosTerminal | have |
| D4 | the shelf of treats and leads (for sale) | -148.7, -733.77 | 6.6 × 1.25 | the street (north) | Copper Spoon's shelving (code); the treat bags and coiled leads from parts | parts |
| D5 | owners' bench | -143.2, -733.95 | 4.4 × 1.6 | the street (north) | Bench | have |
| D6 | the daycare's paw sign and the day's board, over the counter | -157.7, -740.92 | - | the back (south) | parts (TP.whiteboard for the day's board) | parts |
| D7 | round dog bed, large | -183.4, -739.4 | 3.2 × 3.2 | - | the round dog bed, large (Julie's yes, item 10) | **new** |
| D8 | round dog bed, large | -183.4, -729.1 | 3.2 × 3.2 | - | the round dog bed, large (item 10) | **new** |
| D9 | round dog bed, large | -183.4, -725.9 | 3.2 × 3.2 | - | the round dog bed, large (item 10) | **new** |
| D10 | the toy box (balls, rope toys, a squeaky bone) | -170.8, -740.4 | 2.4 × 1.2 | the back (south) | parts (a timber box; the toys from parts) | parts |
| D11 | water bowl | -172.6, -740.4 | 1.2 × 1.2 | the back (south) | DogWaterBowl (a Candidate: pictures first) | *pictures first* |
| D12 | water bowl | -175.75, -729.2 | 1.2 × 1.2 | west | DogWaterBowl (pictures first) | *pictures first* |
| D13 | leads on hooks and a towel shelf by the yard door | -184.93, -722 | - | east | parts | parts |
| D14 | low open kennel | -173.55, -729.37 | 2.6 × 2.96 | east | the low open kennel (Julie's yes, item 10) | **new** |
| D15 | low open kennel | -173.55, -726.41 | 2.6 × 2.96 | east | the low open kennel (item 10) | **new** |
| D16 | low open kennel | -173.55, -723.44 | 2.6 × 2.96 | east | the low open kennel (item 10) | **new** |
| D17 | low open kennel | -173.55, -720.48 | 2.6 × 2.96 | east | the low open kennel (item 10) | **new** |
| D18 | water bowl | -167.7, -719.6 | 1.2 × 1.2 | west | DogWaterBowl (pictures first) | *pictures first* |
| D19 | round dog bed, small | -165.7, -724.6 | 2.2 × 2.2 | - | the round dog bed, small (item 10) | **new** |
| D20 | round dog bed, small | -165.7, -722.3 | 2.2 × 2.2 | - | the round dog bed, small (item 10) | **new** |
| D21 | round dog bed, small | -165.7, -720.05 | 2.2 × 2.1 | - | the round dog bed, small (item 10) | **new** |
| D22 | water bowl | -166.2, -730.25 | 1.2 × 1.2 | the back (south) | DogWaterBowl (pictures first) | *pictures first* |
| D23 | the dog bath: a raised tub with steps, its hose | -158.6, -721.8 | 2.5 × 5.6 | east | parts (white tub, steps); TradeFaucet | parts |
| D24 | the grooming table, its arm and the dryer over it | -153.4, -730.85 | 2.5 × 4 | west | parts | parts |
| D25 | a wall shelf of shampoos and towels | -159.77, -726.5 | - | east | parts | parts |
| D26 | kitchenette: the fridge under, the microwave, brewer and a sink on it | -143.5, -731.65 | 5 × 2.4 | the back (south) | CateringMiniFridge, CateringMicrowave, TCCoffeeBrewer; the counter and sink from parts | have |
| D27 | staff lockers | -143.93, -719.62 | 5.85 × 1.25 | the street (north) | parts | parts |
| D28 | coat hooks and the dogs' day sheets | -151.77, -722.25 | - | east | parts | parts |
| D29 | toilet, grab bars | -150.65, -731.55 | 2.4 × 2.6 | the back (south) | SawyerToilet, GrabBar | have |
| D30 | vanity and mirror | -147.8, -731.83 | 3 × 2.05 | the back (south) | SawyerVanity | have |

### The yard (World's, at picture 49's places)

| # | Piece | Centre (x, z) | Size | Faces | From | Status |
|---|---|---|---|---|---|---|
| Y1 | the fence, 5 high | -164, -707 | - | - | the dog run's black railing (WillowCrescentPark.luau) | have |
| Y2 | two gates in a row from the yard door | -180, -716.5 | 6 × 3 | - | the dog run's double gate (WillowCrescentPark.luau) | have |
| Y3 | the walk-out gate, 6 wide, to the path | -143, -696 | - | - | the dog run's gate, made 6 wide | have |
| Y4 | artificial grass | -164, -707 | - | - | a turf texture on the yard's ground (parts) | parts |
| Y5 | the agility tunnel | -177.6, -708.5 | 12.8 × 6.6 | - | the agility tunnel (Julie's yes, item 10) | **new** |
| Y6 | the ramp (an A-frame) | -161.5, -710.75 | 9 × 2.5 | - | parts (timber, non-slip slats) | parts |
| Y7 | three jumps | -148, -712.25 | 11.2 × 0.5 | - | parts (two posts and a bar each) | parts |
| Y8 | the splash pool | -176, -701 | 5.2 × 5.2 | - | parts (a low round pool, its water a surface) | parts |
| Y9 | the paved pad round it, 11 × 8 (the yard washer's place) | -176, -701 | - | - | parts (pavers) | parts |
| Y10 | the shade sail on three posts | -157.5, -703.5 | - | - | parts (smooth, not Fabric) | parts |
| Y11 | the bench | -186, -714 | 1 × 4 | - | Bench | have |
| Y12 | the tap, on the back wall by the bowls | -166.7, -717.9 | - | - | TradeFaucet on a post | have |
| Y13 | water bowl | -168, -717.3 | 1.2 × 1.2 | the back (south) | DogWaterBowl (pictures first) | *pictures first* |
| Y14 | water bowl | -165.4, -717.3 | 1.2 × 1.2 | the back (south) | DogWaterBowl (pictures first) | *pictures first* |
| Y15 | the dog-waste bin and bag station, by the walk-out gate | -147.7, -696.9 | 1.4 × 1.4 | - | ParkDogBagStation, ParkLitterBin | have |
| Y16 | where two dogs wait, 6 × 6 (kept clear) | -143, -699 | - | - | nothing stands there | parts |

### Walls this plan assumes

The shells are World's. The plan takes the outer walls as 1 thick: the bank's inside faces at x −93 and −46, z −741 and −703; the daycare's at x −185 and −141, z −741 and −719. Inside walls are 0.3 thick:

- **The bank:**
  - the lobby's glass sides at x −75 to −74.7 and −64.3 to −64, from the front to z −735.55, and its inner front at z −735.85 to −735.55 with the inner doors at x −73.7 to −65.3;
  - the advisers' glass front at x −57.45 to −57.15 (doors at z −732.5 to −728.5 and −723.5 to −719.5), going on as the staff room's west wall (its door at z −716.15 to −712.15);
  - the offices' walls at z −735.25 to −734.95, −726.15 to −725.85 and −717.05 to −716.75;
  - the teller line at z −718.15 to −717.85 (the counter x −86 to −68, the staff door x −66 to −62);
  - the back rooms' wall at z −711.15 to −710.85 (the cash room's door x −91 to −87, the back office's x −61.45 to −57.45), with walls at x −85.15 to −84.85 and −75.15 to −74.85 behind it;
  - the washroom's north wall at z −709 to −708.7 (its door x −57.15 to −53.15).
- **The daycare:**
  - the play room's east wall at x −160.15 to −159.85 (its gate from reception at z −740 to −736);
  - the play room's south wall at z −731.15 to −730.85 from x −175.15 (the nap room's door x −171.1 to −167.1, the small dogs' x −164.15 to −160.15);
  - walls at x −175.15 to −174.85 and −167.1 to −166.8 between the back rooms;
  - reception's south wall at z −733.15 to −732.85 (grooming's door x −159.85 to −155.85);
  - grooming | the staff room at x −152.15 to −151.85 (the door z −723.85 to −719.85);
  - the washroom's walls at x −146.3 to −146 and z −725.15 to −724.85 (its door x −151.85 to −147.85).

### Doors and their clear areas

| Place | Front door (clear inside) | Back door (its 6 × 3 inside) | Other doors' clear areas |
|---|---|---|---|
| The bank | the bronze doors x −73.7 to −65.3 (x −74.7 to −64.3, z −741 to −736, all inside the lobby) | the courier's door, 3 wide, z −706 to −703 on the west wall (x −93 to −90, z −709 to −703, in the cash room); the hand-over spot outside x −99 to −94, z −706 to −701 | the lobby's inner doors, the offices', the staff door, the cash room's, the back office's, the staff room's and the washroom's, each 5 deep, both sides |
| The daycare | x −149.5 to −144.5 in the gabled porch (x −150.5 to −143.5, z −741 to −736) | the staff door, z −727 to −723 on the east wall, about 10 from the delivery bay (9.4 to its corner, up the daycare's walk) (x −144 to −141, z −728 to −722, in the staff room) | the play room's gate, grooming's, the nap room's, the small dogs', the staff room's and the washroom's doors, each 5 deep, both sides; the yard door x −183 to −177 (x −184 to −176, z −724 to −719 inside; the two gates outside are World's) |

The counter flaps (the bank's staff door is locked) keep guests on their side. The daycare's flap is 4 wide, so the floor behind it is reached by a 4-wide walk.

## New pieces (Julie's yes, 2026-12-31, APPROVALS item 10)

Julie said yes to nine new pieces for Restaurant Row, the bank and the daycare: "Yes, make all nine". World generates them with Studio's generator, and Julie sees a picture of each before it stays. Five are for site 18. Each sits in the place its list gives:

1. **The cash machine, without a real bank's name** (B10): in the boulevard wall near the corner, z −740 to −737 (picture 49's place), its face to the walk. Inside, its back is in a panelled cupboard (B11).
2. **The round steel strongroom door, shut** (B8): on the strongroom's north wall, its face to the hall, seen over the counter. Its place is 7 wide and stands 0.45 out from the wall, about 7.5 high. No Metal: the steel look comes from its texture or a smooth grey (202, 201, 199).
3. **The low open kennel** (D14 to D17, four in the nap room): each 2.6 deep, 2.96 wide and about 2.6 high, open to the walk on the east.
4. **The round dog bed, in two sizes:** large, 3.2 across (D7 to D9, the big play room); small, 2.2 across (D19 to D21, the small dogs' room).
5. **The agility tunnel** (Y5, in the yard): along the curve picture 49 draws. The yard is World's.

No other generated piece is used.

**Built from parts, new to these two:**

- the bank: the queue posts and belt; the writing desk; the cash machine's cupboard; the deposit safe and the cash trolley;
- the daycare: the reception counter's flap, the toy box and toys, the dog bath, the grooming table and dryer, the lockers;
- the yard: the ramp, the jumps, the splash pool and the shade sail.

**Copied from builders:** Town Hall's counter and screens, Town Hall's pendant, the Enterprise Center's desk, Copper Spoon's shelving code (the treat shelf, with nothing from its dining room), MainStreet's shop counter (the daycare's reception counter, in sage and timber), and the dog run's railing and gates (WillowCrescentPark).

## For World's builder

- **Positions:** each piece's place is in the lists. Centre each library model in its place, facing where the list says. If a model turns out bigger than its place, change the place in the script and run it again: it says at once whether every rule still holds.
- **Lights:** the counts above are the most each place uses. None casts shadows.
- **Materials:**
  - No Metal on anything seen, because it reads brass on phones. The queue posts, the bronze trims and the strongroom door are smooth finishes in their colours. The deposit safe is a smooth steel grey.
  - No Fabric on the queue's belt or the yard's shade sail: a plain smooth finish.
- **For the jobs:**
  - a WorkEntrance just inside each front door, in its clear area;
  - the banking hall is the swept floor. The queue posts and belt are walk-through (they don't collide), as chairs are, so the 5-wide way sweeps under them;
  - inside glass (the lobby's sides and inner doors, the teller screens, the advisers' glass) is named something other than "Glass", so only the street windows count for window washing, unless Gameplay asks for it;
  - the courier's hand-over spot outside the side door is on the car park's end and is never marked as a stall;
  - the dog bowls' places are kept, and each bowl keeps 3 clear before it. The bowls stand only after Julie has seen pictures.
- **Parts:** each place is well under 2,000. The bank is about 600 (the counter and screens, the queue, five desks, the panelled cupboard); the daycare about 450 (the counter, the bath, the grooming table, the shelf and its treats, the toys).
- **The dogs:** nothing here moves or has a script. Where dogs walk, sleep and drink is planned, so Gameplay can use these places later.
