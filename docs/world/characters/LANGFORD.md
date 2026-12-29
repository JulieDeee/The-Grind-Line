# Mr. Langford: his figure at his desk (World, 2026-12-28; a draft in Studio, for Julie)

Fernway Property Care's property manager, met at his desk upstairs in office B (office 2) from Level 15. He follows
the [character standard](../CHARACTER_STANDARD.md), with Mrs. Henderson ([HENDERSON.md](HENDERSON.md)) as the worked
example.

**Status:** Executive Development asked for a draft in Studio in World's turn of version 156, with pictures for Julie.
**Made** in World's turn 3 of the save after 156 (2026-12-28, Edit, not saved), and a second draft in World's short slot after the certificate (try 2c); both wait for Julie ("Generation tries" below).
**Seen in the office with his own maps recoloured** in World's turn 4 of the save after 159 (2026-12-29, Edit, nothing uploaded or saved), with both ways of sitting, for Julie ("In the office, recoloured" at the end).
**At his desk** since World's turn 6b of the save after 159 (2026-12-29, Edit, not saved): still, with his seven
uploaded maps, hands on the desk ("At his desk" at the end). What follows about the draft not being seen predates this.
**Players don't see it until Julie says yes:** the draft lives in `ServerStorage.ResidentDrafts.Langford`. It comes
into his chair only for the pictures, and goes back by its exact path straight after. Nothing about him in the game
changes: his call, his message and the button at his desk are Gameplay's, and work without the figure
(`docs/gameplay/LEVEL_15_BUILD.md`).

## Where everything is

- **The portrait:** `customers/New Customers/customer_langford.png` (asset 134571631716796). Its words are in
  `docs/gameplay/CUSTOMER_PORTRAIT_REGISTER.md`.
- **His id:** `Langford` (`Config/NPCs.luau`).
- **His desk and chair** (read in Studio, 2026-12-28):
  - office B's `FurnitureB.Upper.Office2`;
  - the desk at (521.35, -814.0), 5.0 × 2.8, its top at 16.2 (the floor is at 13.2);
  - his chair, the `CateringConferenceChair` at (521.75, -811.2), facing -z, toward the desk and the door;
  - the screen slid aside so it doesn't hide his face, the site plan open in front of him, his name by the door
    ([OFFICE_PARK_FURNISHING.md](../OFFICE_PARK_FURNISHING.md), "Mr. Langford's office").

## The look

**From the portrait:**
- short, neat black locs to about the ears, a little grey at the temples;
- a short trimmed black beard, grey on the chin;
- warm deep brown skin and warm brown eyes;
- a broad, welcoming smile;
- a fern-green knit quarter-zip pullover with a silver zip, over a crisp white collared shirt;
- no glasses, no hat, nothing in his hands.

**Proposed, as the portrait stops at the chest:**
- straight charcoal-grey trousers;
- dark brown leather lace-up shoes.

The standard asks for these to be approved before generating. Executive Development (2026-12-28): draft him with
the charcoal trousers and dark brown shoes, so Julie sees them in the pictures and decides there. If she wants others,
he is generated again, and nothing else changes.

## The description, for `generate_avatar`

Pipeline `npc`, static head (`dynamicHead` false), standard R15 (`r15Plus` false), `async` true. Two at a time at most,
and never while a playtest runs.

> A friendly, confident Black man about 44 years old with realistic adult human proportions: about seven and a half
> heads tall, a normal-sized head, average height and a fit, solid build. Premium stylized realism, like a
> high-quality modern 3D animated film, not chibi, not cartoonish. Short neat black locs, about ear length, with a
> little grey at the temples. Warm deep brown skin, warm brown eyes, a short trimmed black beard with grey on the chin,
> a broad welcoming smile. No glasses, no hat. A fern-green knit quarter-zip pullover, the deep forest green of a fern
> leaf, not olive, not teal and not bright green, with a silver zip half open, over a crisp white collared shirt whose
> collar shows at the neck. Straight full-length charcoal-grey trousers, plain dark grey with no blue or brown tint.
> Dark brown leather lace-up shoes.

### The second round's words (Executive Development, 2026-12-28)

Executive Development asked for one more round before Julie decides, so she has two drafts to choose from. It also
set the three things to fix:
- the skin as warm and as light as the portrait's;
- the brows lower and relaxed, with a calm, friendly smile;
- the silver zip.

The first draft is kept as it is.

**The portrait, sampled:** the cheeks and forehead are about (180–200, 100–120, 65–85), a warm golden brown. The first
draft's face in the office reads about (75–140, 15–50, 2–15), much darker and redder. In daylight it is still dark
and red (picture 04a), so most of the difference is the generator's colour, not only the window behind him. A
picture lit from the front checks this.

Everything else stays word for word: the build, the locs, the beard, the green, the collar, the trousers and the
shoes. The changed words are in bold.

> A friendly, **calm** and confident Black man about 44 years old with realistic adult human proportions: about seven
> and a half heads tall, a normal-sized head, average height and a fit, solid build. Premium stylized realism, like a
> high-quality modern 3D animated film, not chibi, not cartoonish. Short neat black locs, about ear length, **ending
> above the jaw,** with a little grey at the temples. **Warm medium-brown skin with a golden undertone, the light warm
> brown of caramel, not dark, not deep and not reddish.** Warm brown eyes, **relaxed and softly crinkled from smiling.
> Natural, relaxed eyebrows sitting low and level just above the eyes, not raised and not arched.** A short trimmed
> black beard with grey on the chin. **A calm, friendly, easy smile showing the upper teeth, warm and relaxed, never
> surprised or wide-eyed.** No glasses, no hat. A fern-green knit quarter-zip pullover, the deep forest green of a
> fern leaf, not olive, not teal and not bright green, with **a bright, shiny silver metal zip and a long silver zip
> pull, half open and clearly visible down the front,** over a crisp white collared shirt whose **pointed, buttoned
> collar** shows at the neck. Straight full-length charcoal-grey trousers, plain dark grey with no blue or brown tint.
> Dark brown leather lace-up shoes.

**The tries:** up to three, two at a time at most.
1. **Tries 2a and 2b:** these words, generated twice, since one generation can drift on its own.
2. **Try 2c, only if needed:** one more, with the words pushed further on whatever both of those missed.

Try 2c was needed. Its words are those above with two changes:
- **The smile:** "a broad, warm, welcoming smile with the lips parted and the upper teeth clearly showing, happy and relaxed, never surprised or wide-eyed".
- **The zip:** "a polished silver metal zip, chrome-coloured, not gold and not brass, and a long silver zip pull".

The eyes became "soft and smiling, a little crinkled at the corners".

## Seated, for the pictures

- **The arms first:** if the body comes in an A-pose, the arms are turned down, as Mrs. Henderson's were. The
  untouched body is kept as `Langford as generated`.
- **Then the seated pose**, done in Edit as the standard says:
  - every part anchored and the joints disabled;
  - each part placed from its parent joint, root outward;
  - the hips on the chair's seat, the thighs level, the knees bent to the floor under the desk (its underside is 2.8
    above the floor, with 4.2 clear between the panel ends);
  - the forearms resting on the desk's edge, the head up toward the door.
- **Nothing is published for the draft:** it's a still pose, not an animation (Executive Development: "A still pose is
  right for the draft. No animation is published"; it asks Julie about the animation with the pictures).
- **For the game, after Julie's yes:**
  - a seated idle (breathing, a glance at the plan, a look up) made with `generate_animation`;
  - published to the experience owner's account, which is an upload, so it needs Julie's yes;
  - the figure then drawn by Gameplay's `ResidentController` from `ReplicatedStorage.Residents.Langford`, with the
    attribute `NpcId` = `Langford`;
  - every part `CanCollide`, `CanQuery` and `CanTouch` false, `Massless`, so he never blocks the desk's button or the
    visitors.

## Checks before the pictures

- **Against the portrait:** the face, the locs, the beard's grey, the skin, and the green, which must not be olive or
  teal. The generator drifts on colours, and a wrong colour can't be fixed in Studio: it means generating again.
- **Height:** beside a standard player avatar, about 6 studs with his hair.
- **Triangles,** counted with `AssetService:CreateEditableMeshAsync` on each MeshPart. The generator makes about 49,000
  to 50,000, against the standard's 10,000; he is one body, drawn in one room.
- **Ownership:** every mesh and texture owned by the experience's owner (`MarketplaceService:GetProductInfo` against
  `game.CreatorId`).
- **In his chair:** nothing passes through the desk or the chair. His face isn't hidden from the door or from the
  visitors' chairs. The way in to the desk's front, the visitors' chairs and the three players' room stay as checked
  in Level 14's QA (F5).

## Pictures for Julie (`captures/langford-2026-12-28/`, the 156 turn)

1. From the office door at eye height: the view a player has stepping off the stair.
2. From the visitors' side of the desk, close: his face and smile.
3. His face beside the portrait.
4. Standing, beside a standard player avatar: front, side and back, as generated, with the trousers and shoes.
5. The view from the door again on the simulated phone (iPhone 17 Pro, landscape).

## Generation tries

**Try 1 (2026-12-28, World's turn 3 of the save after 156), kept as the draft.**

- **Made with** `generate_avatar`: the name `Langford`, the npc pipeline, no dynamic head, the description above word for word. Nothing was refused.
- **In `ServerStorage.ResidentDrafts`**, nothing in Workspace:
  - `Langford as generated`: the untouched body, in its A-pose;
  - `Langford`: the same body with the arms turned down (about 42 degrees each, now pointing 0.06 out, 1.0 down, 0.03 back), the shoulder, elbow and wrist frames squared, no gap at any joint; the rig for any animation later;
  - `Langford seated (still pose)`: the seated pose for the pictures (below).
- **Checks:**
  - **height** 6.01 studs with his hair, the same as the residents (a standard blocky player avatar is 5.18);
  - **triangles:** 50,707 in 15 meshes;
  - **ownership:** all 60 of its meshes and maps are owned by the experience's owner (`GetProductInfo` against `game.CreatorId`);
  - **the rig:** standard R15 with Roblox's new joints, 15 of them.
- **Against the portrait** (`captures/langford-2026-12-28/03-face-beside-the-portrait.jpg`):
  - **close:** the short black locs, a little grey at the temple, the short beard grey on the chin, the warm brown eyes, the broad smile with teeth, the white collar inside a fern-green quarter-zip, the charcoal trousers and dark brown lace-ups;
  - **different, for Julie to judge:**
    - his skin reads darker and redder than the portrait's warm brown;
    - his brows sit high and his eyes wide, so the smile reads a little surprised next to the portrait's calm one;
    - the zip is a dark line, not a silver one;
    - the locs reach a little lower, to the jaw;
    - the white collar reads as a soft V rather than a buttoned collar;
    - indoors the green reads deeper and darker than the portrait's; in daylight it's the portrait's fern green. It is neither olive nor teal.

  A different face or colour can't be fixed in Studio: it means generating again.
- **Seated, in Edit** (every part anchored, the joints off, each part placed from its parent joint, root outward):
  - the hips on the seat, the thighs level, the shins down to the floor under the desk, the feet flat;
  - leaning 8 degrees toward the desk, the head upright, facing the door;
  - the forearms reaching to the desk's front edge, the hands flat on it, palms down.
- **Measured in his chair, before the pictures:**
  - 0.05 into the seat's cushion at most, 0.02 off the backrest;
  - the hands 0.03 above the desk top: nothing passes through the desk, the chair, the screen or the plan;
  - the feet 0.01 into the floor.
  - His face is clear from the door and from the visitors' chairs (pictures 01 and 02).
- **Then back by its exact path:** `Workspace.GP_LangfordSeat` became `ServerStorage.ResidentDrafts.Langford seated (still pose)`. No figure is left in Workspace.
- **Nothing published,** no animation made. The first pose had the hands on their sides, like claws (`x-first-pose-hands-on-their-sides.jpg`). The second turned them flat.
- **Pictures** (`captures/langford-2026-12-28/`):
  1. `01a` from the stair's head, through the door at eye height; `01b` from the doorway;
  2. `02a` from the visitors' side, close; `02b` the hands on the desk; `02c` from the side, in the chair;
  3. `03` his face beside the portrait;
  4. `04a`, `04b` and `04c` standing as generated, beside a standard player avatar: front, side and back;
  5. `05` from the stair's head on the simulated iPhone 17 Pro, landscape.

**Try 2 (2026-12-28, World's short slot in the save after 156): three generations; 2c is the second draft.**

The first draft is kept, untouched. Nothing was refused. All three are made with `generate_avatar`, the npc pipeline,
no dynamic head and standard R15, from the second round's words.

- **Checks, all three:**
  - height 6.00 studs with the hair, as the first draft (6.01);
  - 49,889 to 51,117 triangles in 15 meshes, with the 15 joints;
  - all 60 meshes and maps of each owned by the experience's owner (`GetProductInfo` against `game.CreatorId`).
- **The skin, read from each head's colour map** (the average of its skin pixels, not a picture):

  | | Skin colour |
  |---|---|
  | The portrait (sampled from the picture) | about 180–200, 100–120, 65–85 |
  | First draft | 113, 62, 42 |
  | Try 2a | 168, 102, 72 |
  | Try 2b | 132, 79, 56 |
  | Try 2c | 141, 89, 58 |

  So **most of the first draft's darkness is its own colour.** The window behind him makes it darker still at the
  desk: `06a` is at the desk with the window behind him, and `06b` has the sun in front of him. A light placed in
  front of him at the desk for the picture showed no change in Studio's view, so the sun stands in for it (`06b`).
- **The three, against the portrait** (`09`, each with the sun in front of it):
  - **2a:**
    - the nearest skin, a silver zip with a long pull, a pointed buttoned collar, low relaxed brows;
    - but the mouth is closed and full, with no smile;
    - the beard's grey reads a little blue.
  - **2b:**
    - a calm smile with teeth, low relaxed brows, grey at the temples and on the chin, the skin lighter;
    - but the zip is brass, not silver;
    - the locs are longer, past the ears;
    - the trousers are a lighter grey.
  - **2c, the second draft:**
    - the broad, warm smile with teeth closest to the portrait's, with low relaxed brows, soft smiling eyes and
      warm medium-brown skin;
    - **still to judge:** the zip is again a dark line, not silver; the hair is drawn back like braids, with short
      locs at the ears, not the portrait's fuller locs; little grey shows in the beard; the green reads deep indoors.
  - The knit of 2a's and 2b's pullovers shows small pale flecks from a few studs away; 2c's doesn't.
- **In `ServerStorage.ResidentDrafts`** (nothing in Workspace):
  - `Langford try 2a as generated`, `Langford try 2a`, `Langford try 2b as generated`, `Langford try 2b` (the last two
    are copies as generated, their arms not turned);
  - `Langford try 2c as generated`;
  - `Langford try 2c`, with the arms turned down (about 35 degrees each, the same frames squared as the first draft's);
  - `Langford try 2c seated (still pose)`.
- **Seated** the same way as the first draft, with its numbers. Measured against the visible body:
  - the forearms 0.08 above the desk top, a hand 0.04 above the mouse pad;
  - 0.01 into the seat's cushion, 0.06 off the backrest;
  - the feet 0.01 into the floor.

  The overlap list by collision shapes (the body's are coarse, `Default`) names the desk top and the mouse pad as
  well. The rays show the visible body doesn't reach them.
- **Pictures** (`captures/langford-2026-12-28/round2/`):
  - `06a` the first draft at the desk, the window behind him; `06b` the first draft with the sun in front;
  - `07a`, `07b` and `07c` the three tries' faces with the sun in front; `08` the first draft, 2a and 2b standing;
  - `09` the four drafts beside the portrait;
  - `10` the two drafts at the desk beside the portrait (`10a`: the second draft's face alone);
  - `11` the second draft from the visitors' side;
  - `12` from the stair's head on the simulated iPhone 17 Pro, landscape.
- **Nothing published,** no animation made. Julie chooses between the two drafts. If she wants 2a's or 2b's face
  instead, those are kept, unturned, and seat the same way.

## The sweater's green and a silver zip, worked out on disk (2026-12-28)

**Executive Development (after Julie's "2nd draft of langford looks much better!"):** go on with 2c; his sweater reads
almost black at the desk. Can its green be brightened to the portrait's without generating again (the colour map or a
tint, with the face, shirt and trousers unchanged), and the same for a silver zip? Pictures come to Julie before he
goes in.

**Done on disk only:** no Studio turn and no upload. Try 2c's own maps and meshes were read from Studio's cache. The
tools are in Executive Development's notes, `langford-sweater-2026-12-28/`.

- **A tint can't do it.** `SurfaceAppearance.Color` multiplies a part's map, so it only darkens. It also covers the
  whole part: the torso's map carries the shirt and the zip, and the head's map carries the face and the collar.
- **His colour maps can.** He has 15. Seven carry the sweater:

  | Part | Map | What changes |
  |---|---|---|
  | Upper torso | 4096 | The sweater, and the zip |
  | Four sleeves | 2048 (one is 1024) | The sweater |
  | Lower torso | 2048 | The hem |
  | Head | 2048 | The collar, which is drawn on the head's map |

  - The hands, legs and feet are untouched. The green blobs in their maps lie outside the surface, 0.00 of their area.
  - **The change:** each green texel is multiplied by (2.10, 1.52, 2.30), with a soft edge. The sweater's average moves
    from (29, 54, 23) to (61, 81, 51); the portrait's chest is (57–65, 76–87, 49–57).
  - **Checked texel by texel:** only green texels change. The zip changes too, as below. The skin, face, beard, hair,
    shirt and trousers are identical.
- **The zip:** a narrow raised strip from the V down, about a tenth of the torso's height, with its slider at the top. Its UV strips
  are its own, and it was painted dark grey (about 24, 24, 24).
  - Its 20,277 texels are repainted steel grey, (158, 159, 160) at the middle of its shading, which is kept. That is
    next to Julie's chrome, E (154, 155, 156).
  - Only the colour changes. The shine maps stay: a smooth grey reads as steel on phones, as the kitchens found.
  - The portrait's long pull isn't in his shape. It would need a small steel tab of its own at the zip's foot,
    built in the world, not generated.
- **Pictures** (`captures/langford-2026-12-28/round2/sweater/`): `13` shows the torso, collar and zip before and after,
  beside the portrait. They are renders of his own meshes in flat studio light, not the office.
  - How he reads at the desk can only be shown in Studio. An estimate drawn on the desk picture can't show it: that
    picture's darks have almost no blue left (11, 23, 1).
  - The new maps are in `…/sweater/maps/`. They are not committed: the head's map carries his face as generated.
- **To see it in Studio without uploading:**
  - a `GP_` copy of the seated draft, with his own maps recoloured live (an `EditableImage` on each part, at most 1024
    across, so a little softer than the final);
  - the three pictures, at the desk, from the visitors' side and on the phone;
  - then the copy removed by its path; nothing saved.
- **To keep it:** the seven new maps uploaded and set on his parts in Edit. Uploads need Julie's yes. The head's map is
  his generated face and collar, not the portrait on file.

### What he needs to go in

1. **Julie's yes on the pictures**, and on the uploads if she wants the brighter green.
2. **A way to sit.** Julie chose the still figure (2026-12-29; "In the office, recoloured" below). The three were:
   - **A still figure**, no animation and no upload. The seated draft goes into his chair as it is: anchored, the
     joints off, touching nothing (`CanCollide`, `CanQuery`, `CanTouch` false), no name or health shown. He never
     moves, and he looks exactly like the pictures. World places him.
   - **Drawn by Gameplay's `ResidentController`**, with animations already in the game, so no upload:
     - Roblox's own R15 sit, free for any game, which the pedestrians on benches use, and the customers' idle;
     - but that sit rests his hands in his lap, not on the desk, so it needs pictures of its own;
     - Gameplay's part is his entry and his seat height.
   - **A seated idle of his own** (breathing, a glance at the plan, a look up), made with `generate_animation`. It's
     published to the owner's account, which is an upload, so it needs Julie's yes. Drawn as above.
3. **Gameplay checks the desk's button** with him in the chair. The button works without him today.

## In the office, recoloured (World's turn 4 of the save after 159, 2026-12-29)

Executive Development's yes of 2026-12-28: a short turn with his own maps recoloured on a `GP_` copy, nothing uploaded
or saved, the same three pictures as before, and the two ways of sitting side by side.

- **Studio took the `EditableImage`s** (no refusal), at the maps' full size, not 1024: maps 4096 and 2048 across
  loaded and drew whole. So the pictures are as sharp as uploaded maps would be.
- **Seven maps recoloured in Studio** by the disk recipe above (the same green margin, the same gains, the zip steel):
  - the sweater, all seven parts: green about (30, 54, 23) became about (62, 82, 52);
  - the zip: 20,277 texels of the torso's map, from the zip mask on disk, became steel.
  - Studio reads the maps a shade differently from the disk copies (sums 0.1 to 0.3% apart). The averages match the
    disk figures.
- **What it shows:** the sweater reads fern green, close to the portrait, and the zip a thin silver line. The phone
  view reads as well as the desk one. The door's name plate still reads "MR. LANGFORD PROPERTY MANAGER".
- **The two ways of sitting**, both in his chair, both recoloured:
  - **(a) the still figure:** his hands rest on the desk, over the plan, as in the 156 pictures;
  - **(b) Roblox's own R15 sit** (2506281703), played as Gameplay's `ResidentController` plays a seated resident (the
    same settings: anchored, nothing colliding, the animation at Idle priority), stepped in Edit, with his hips at the
    still figure's height. He sits upright with his hands in his lap, under the desk's edge, so from the visitors'
    side only his shoulders and head show over the desk. It wasn't drawn by the controller itself: that needs a
    resident entry, which is Gameplay's file.
  - No animation was generated: (a) looks right.
- **Cleaned up:** both copies removed by their own references and the seven `EditableImage`s destroyed. `GP_` 0, the
  place at 72,500 parts before the rowing pieces. `ResidentDrafts` is as it was: the drafts keep their own maps (the
  torso's is still 88614453995701).
- **Pictures** (`captures/langford-2026-12-29/`, not committed: the head's map carries his generated face):
  - `a1`, `a2`: at the desk, before and recoloured; `a3`: the portrait, the draft as it is and recoloured, side by side;
  - `b1`, `b2`: from the visitors' side, before and recoloured;
  - `c2`: on the simulated iPhone 17 Pro, from the stair head, recoloured;
  - `d1` to `d3`: (b) Roblox's sit, from the visitors' side, the side and the stair head; `e1`: (a) from the side;
  - `f`: (a) and (b) side by side, from the visitors' side and from the side.
- **To keep the green:** the seven recoloured maps uploaded and set on his parts in Edit, with Julie's yes. Executive
  Development asks her for that with these pictures.
- **Julie chose (a), the still figure** ("pose a i think", 2026-12-29, through Executive Development;
  APPROVALS_2026-12-29.md, item 2). So he sits as a still figure, with no animation, and World places him.
- **When he goes in, his hands rest on the desk** (Executive Development, 2026-12-29). In the side view of (a) they
  hover a little above the desk's top, so lower them onto it, touching it but not sunk into it. No Studio turn
  for this until he goes in.

### The seven maps, uploaded (2026-12-29)

Julie's "Yes, upload them" (APPROVALS_2026-12-29.md, item 2). World uploaded the seven recoloured maps from
`captures/langford-2026-12-28/round2/sweater/maps/`, nothing else: not the zip mask, and no copies.

- **How:** each went up as an Image, not a Decal, through Open Cloud.
- **Moderation:** all seven are **Approved**. Six were approved at once; the right lower arm's was in review at first, then approved.
- **Names:** each is "Property manager - <part> colour map". The description, the same on all seven, names no person.
- **The place:** nothing in it changed. The drafts still carry their old maps.
- **The arm files' names are wrong:** four of them say the wrong arm part. The table follows each map's true part,
  found by its size and its colours against Studio's own recolour of that part:

| Part | New map (Image) | File in the folder | Size | Old map |
|---|---|---|---|---|
| Head | 139254514647054 | `Head-d3a0b51d-new.png` | 2048 | 80425878754876 |
| UpperTorso | 98605301598413 | `UpperTorso-5675d544-new.png` | 4096 | 88614453995701 |
| LowerTorso | 102091188764491 | `LowerTorso-8d3d6b64-new.png` | 2048 | 115287924610645 |
| RightUpperArm | 107187981647692 | `LowerArm-a-81b9b172-new.png` | 2048 | 133042148422627 |
| LeftUpperArm | 134554198028260 | `LowerArm-b-2e407c3e-new.png` | 2048 | 132472929356301 |
| LeftLowerArm | 71890531295037 | `UpperArm-a-ccfb654f-new.png` | 2048 | 137530897624238 |
| RightLowerArm | 106299916965064 | `UpperArm-b-5b099f9d-new.png` | 1024 | 139548909165032 |

**Next, a Studio turn of its own, when Executive Development puts it in the queue:**
1. Set each new map as the `ColorMap` of its part's SurfaceAppearance on the seated draft. Change nothing else: the
   shine maps stay as they are.
2. Seat him in pose (a), with his hands resting on the desk.
3. Check that the torso's map loads at its full 4096.
4. Take the pictures again.

All four were done in World's turn 6b (below). Step 3 turned out differently: Roblox keeps an uploaded image at 1024 at most.

## At his desk (World's turn 6b of the save after 159, 2026-12-29, Edit, not saved)

He sits in office B's upstairs office 2 as `Workspace.Westbridge.Business.OfficePark.LangfordFigure`. The kit's
`LangfordFigure` builder put him there (`tools/westbridge-build/LangfordFigure.luau`, 10687 / 262185744). A
rebuild puts him back. Players can see him before Level 15 opens; he only sits there, with no button.

- **Him:** 16 parts, cloned from `ResidentDrafts["Langford try 2c seated (still pose)"]`, which is unchanged.
  - Every part is anchored. No part collides, takes touches or blocks rays.
  - 15 cast shadows, as his chair's do.
  - No script, no animator, no Humanoid.
- **His seven maps** are on (the ids above).
- **His hands:** each forearm turns down about its elbow, then each hand about its wrist (left 1.26° and 0°, right
  0.67° and 6.04°). Measured from their meshes, each forearm and hand now sits 0.005 above what lies under it,
  touching it and not sunk in: both forearms the desk, the left hand the mouse pad, the right hand the desk.
- **The office:** none of its 2,596 parts moved or went. The place went from 72,541 parts to 72,557.
- **Play:** a player walked in front of the desk, round both ends and behind it through his chair's space, and never stuck.
  After the Play started, all 16 parts were still anchored and none collided, and none had moved.
- **The torso's map is stored at 1024, not 4096.** Roblox keeps every uploaded image at 1024 at most; the old torso
  map, made by Roblox's avatar generator, reads 4096. At his desk the 1024 maps look whole.
- **Keep his ball-socket joints on.** The first build switched off all his joints. That opened gaps at his shoulders
  and dark marks along his collar, where his skin crosses from one part to the next. Tried on test copies:
  - with the old maps, the gaps stayed;
  - the draft with the new maps was whole, with or without its Humanoid;
  - tipping only the hands, or changing only the collision and shadow settings, left him whole;
  - switching off only the 14 ball sockets opened the gaps.
  So the builder leaves his joints as drafted. With every part anchored, they hold nothing.

Pictures, `captures/langford-desk-2026-12-29/`:
- `1-at-his-desk.jpg`
- `2-visitors-side.jpg`
- `3-phone-iphone-17-pro-sideways.jpg`, from the stair head on the simulated iPhone 17 Pro, held sideways
- `4-collar-and-shoulders-fixed.jpg`
- `5-hands-on-the-desk-level-view.jpg`
- the test sheets `t1-joint-test-maps.jpg` and `t2-joint-test-cause.jpg`
