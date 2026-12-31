# Customer portrait register

Kept by Executive Development. Gameplay sets each customer's `portrait` in `Config/NPCs` from the
asset ids in **Part 1** only.

**Two parts, kept apart on purpose** (Julie, 2026-12-19, late):
- **Part 1, the current soft-3D production standard:** the only portraits that may be uploaded or
  used.
- **Part 2, the retired photorealistic library:** history only. Nothing in Part 2 is ever uploaded,
  used or reused, under any name.

**The check before any upload:** a portrait may be uploaded only if its file is listed in a Part 1
table and is in `customers/New Customers/`. A file found anywhere else, or listed only in Part 2, is
not used. This includes everything in `customers/Portrait Uploads/`.

# Part 1: the current soft-3D production standard

## The standard

- **Style:** soft 3D character portraits, like Maplewood's and the current Westbridge set. Never
  photorealistic.
- **Format:** a neutral grey background, square 1024 × 1024, consistent head-and-shoulders framing.
- **Clothes:** professional work clothes that suit the character's job, with no logos or lettering.
- **Customers:** diverse and distinctive. One face, one character: a face is never given to two
  unrelated characters, and two characters never share a surname.
- **Names:** always Mr., Mrs. or Ms. and a surname, never a first name (Julie, 2026-12-19).
- **Who makes them:** Julie, in OpenArt. The masters go in `customers/New Customers/` (kept out of
  git, like all of `customers/`), and are never edited.
- **Until a portrait is uploaded and verified,** Contacts show the customer's initials.
  - **Verified means:** the upload went through, and the asset is confirmed to have passed
    moderation.
  - Only then does Gameplay set its id.
- **Excluded:** any single asset that was moderated, or isn't cleared, stays out.

## Maplewood's portraits (approved for continued use)

Maplewood's existing soft-3D customer and resident portraits, already in `Config/NPCs`, are
approved for continued use (Julie, 2026-12-19, evening). They are not replaced.

## The current Westbridge set: the 11 Level 11 contacts (made by Julie, 2026-12-19)

- **The files:** `customers/New Customers/`, which holds only Part 1 portraits.
- **Matched by Executive Development** from clothing and role. Julie can swap any pair.
- **Uploaded 2026-12-19** by Executive Development: one test image, then three batches, with no
  errors. **Seen in the game:** Gameplay's slot 2a playtest showed them in Contacts (Mr. Ortiz's and Mrs. Becker's, 2026-12-19, late). Gameplay sets each id as the customer's `portrait` in `Config/NPCs`
  (`rbxassetid://<id>`).
| # | File | Customer | Business, role | Look | Asset ID |
|---|---|---|---|---|---|
| 5 | `openart-image_1797690782710_8e88a678_1797690782786_db016ed0.png` | **Mr. Ortiz** | Westbridge Produce, warehouse manager | Dark hair, beard, green polo | 136379213647585 |
| 11 | `openart-wr3NqOLYwbetB5XYbAc62_ZxI4rTD4_1797690790588_9584ade0.png` | **Mrs. Becker** | Harvest Foods (formerly Keystone Foods), operations manager | Blonde, glasses, navy blazer | 111928550106367 |
| 2 | `openart-2HUOJuOCw0VuwlgmwF96_QbBVu2mD_1797690790844_65d0d46c.png` | **Ms. Moretti** | The Copper Spoon Catering Co., head chef | Chef's whites, hair pinned up | 71059082753638 |
| 1 | `openart-17kMC4qKgNe1Qjvx5vCc4_kt46Sixw_1797690796321_a9242209.png` | **Mr. Sawyer** | Sawyer Lumber & Building Supply, owner | Beard, red plaid flannel | 109451657438329 |
| 10 | `openart-KrKYeFqBrtxR9n_gtg7ax_JF5ieRl6_1797690794864_8c8b5cdd.png` | **Mrs. Chen** | Star Laundry, manager | Black bob, dark blazer, lilac blouse | 73481481813686 |
| 3 | `openart-aJqwAYnTWMZWFreB_GCoj_ySRSFnpI_1797690794814_b4fff138.png` | **Ms. Vasquez** | Brightwater Linen, dispatch lead | Ponytail, teal zip jacket | 114465086556244 |
| 9 | `openart-image_1797690786678_cde88c8a_1797690786936_8feea23b.png` | **Ms. Parker** | Lakeside Event Rentals, event planner | Red hair, cardigan, pink blouse | 102089332060133 |
| 7 | `openart-image_1797690784706_72f2913d_1797690784910_7309e0ee.png` | **Mr. Hayes** | Junction Freight & Parcel, hub supervisor | Glasses, grey beard, navy quilted vest | 73813278289023 |
| 4 | `openart-h4WZ38y4U_4SQIH9uvz-__6nh3aiZz_1797690816971_672b1338.png` | **Mrs. Bennett** | Town Hall, town clerk | Grey curls, pearls, burgundy blazer | 115632929263425 |
| 6 | `openart-image_1797690784529_a95742f5_1797690784588_651eb428.png` | **Mr. Dawson** | Westbridge Travel Center, manager | Greying hair and beard, green work shirt | 108141066703651 |
| 8 | `openart-image_1797690785029_67c2d186_1797690785149_49c95d9c.png` | **Mr. Delgado** | Precision Auto Spa, owner | Dark hair, beard, black polo with teal trim | 120743905155581 |

## Approved: the seven new customers (Julie, 2026-12-19, late; portraits uploaded and verified)

**Approved:** all seven profiles, including Ms. Tran as Westbridge's parks supervisor.
- **The portraits:** made by Julie in OpenArt, in the soft-3D style above. They're in `customers/New Customers/` as `customer_<surname>.png`, each 1024 × 1024.
- **Checked against the profiles** by Executive Development before upload: each one matches its look and role, with no logos or lettering.
- **Uploaded 2026-12-19, late** by Executive Development through Studio, the same way as the 11: Mr. Turner first as the test image, then two batches of three, with no errors. A local server served only these seven files.
- **Verified the same evening:** every id is an Image asset, and Roblox serves each one's thumbnail as the full portrait, not a placeholder. It does that only once an image has passed review.
- **Next:** none of the seven is in `Config/NPCs` yet. Each record goes in with its customer's first jobs in the Level 11 expansion build, after Julie approves those jobs' pay and XP. Gameplay sets the verified portrait (`rbxassetid://<id>`) from the start, so these customers never show initials.

**About the seven:**
- **Surnames:** checked against every customer and draft name already in use. None repeats one.
- **Initials:** none of the first six shares a first letter with any existing customer. Ms. Tran
  shares hers with Mr. Turner.
- **Looks:** chosen to stand apart from the current 11, several of whom have beards, blazers or
  ponytails.

| # | Customer | Business, role | Age | Personality, and how they sound on a call | Appearance | Portrait file | Asset ID |
|---|---|---|---|---|---|---|---|
| 1 | **Mr. Turner** | Westbridge Commercial Motors, general manager | about 52 | A former fleet mechanic who knows trucks inside out. Practical and plain-spoken: "The truck shop floor's a mess after the week we've had. Can you sort it?" | Black man, short grey-flecked hair, clean-shaven, a warm half-smile. Navy polo with a thin yellow stripe at the collar (the dealership's navy and yellow), reading glasses tucked in the placket | `customer_turner.png` | 90733150110668 |
| 2 | **Ms. Jensen** | Motor Row Collision & Recovery, shop manager | about 40 | Calm under pressure. She runs the tow dispatch and the paint booth's schedule, and is precise and quick: "Yard's full and the bay apron needs washing before the next tow comes in." | White woman, dark brown hair in a single braid over one shoulder, a few freckles. Charcoal work shirt with an orange safety stripe across the chest | `customer_jensen.png` | 71035559657058 |
| 3 | **Mr. Ellis** | Westbridge Auto Service, service manager | about 61 | Old-school and friendly. He knows every regular by their car, is chatty and never hurried: "Morning! The service hall could do with a proper sweep, if you've got the time." | Hispanic man, silver hair combed back, a neat silver moustache, laugh lines. Bottle-green work shirt with a plain cream name patch (the shop's green bay doors and cream lettering) | `customer_ellis.png` | 134633640979494 |
| 4 | **Ms. Young** | Economy Motors, sales manager | about 33 | Upbeat and energetic, always closing a deal. Keen to keep the lot looking its best: "We've got buyers coming at noon, and two of the cars on the east row need detailing!" | South Asian woman, long dark hair in a sleek low bun, small gold studs, a big smile. Bright cobalt-blue polo | `customer_young.png` | 82442032755975 |
| 5 | **Mr. Quinn** | Premier Automotive, general manager | about 46 | Polished, courteous and exacting about presentation. Quietly particular: "The showroom glass must be spotless before this afternoon's handover. Thank you." | White man, dark hair neatly styled and greying at the temples, clean-shaven. Charcoal suit, a white open-collar shirt, no tie | `customer_quinn.png` | 109447044813972 |
| 6 | **Mrs. Ingram** | The Transportation & Logistics Academy, facilities manager | about 55 | A former long-haul driver and driving instructor. Safety first, encouraging and organised: "The training warehouse needs sweeping. Stay clear of the court; it's a working yard." | Black woman, short natural grey hair, round tortoiseshell glasses. Dark green fleece jacket over a collared shirt, with a plain lanyard | `customer_ingram.png` | 79794743722778 |
| 7 | **Ms. Tran** | Westbridge's parks supervisor (Town Hall's parks department): the Commons, Maple Creek Trail, Motor Row's walk and the boulevard medians | about 38 | Cheerful and outdoorsy, proud of the Commons: "The event lawn took a beating at the weekend. Could you give it a mow?" | Vietnamese woman, shoulder-length black hair tucked behind her ears, a sunny expression. Olive-green parks jacket with a small plain leaf badge | `customer_tran.png` | 123314749734912 |

**Why the academy's customer is its facilities manager:** that's the role that calls about
cleaning. It leaves the director free for the courses T&L builds later.

**The Enterprise Center's grounds:** still Julie's question A4. If they're included, they need a
building manager, and none is drafted.

## Waiting for Julie's portrait: Fernway Property Care's property manager (2026-12-26)

Julie approved the character's role ("yes i like this idea"): the property manager who calls from Level 15 about whole
properties. **The name is Mr. Langford** (Julie: "langford is fine"). The look below is proposed. **Other names offered:**
Mr. Lockwood, Mr. Lawson. **File:** `customer_langford.png` in `customers/New Customers/`, 1024 × 1024. The upload
needs Julie's yes.

> Soft 3D animated-film style character portrait, head and shoulders, facing the camera. A friendly Black man, about 44, with short neat locs, a short trimmed beard, warm brown eyes and a confident, welcoming smile. He wears a fern-green quarter-zip pullover over a crisp white collared shirt. Smooth stylized skin, softly rounded features, detailed hair and fabric texture, soft even studio lighting. Plain neutral light grey background. Square picture, centered, head near the top with a little space above it, shoulders filling the bottom. Not photorealistic. No logos, no lettering, no name tag, no glasses, no hat, nothing in his hands.

**The portraits are in (Julie, 2026-12-27), uploaded the same day ("Yes, upload all three") and verified:** soft 3D, neutral grey, head and
shoulders, no logos or lettering, 1360 × 1360 each.
- `customer_langford.png`: **Mr. Langford,** matches the prompt. For Fernway Property Care. Asset 134571631716796.
- `customer_lockwood.png`: **Mr. Lockwood,** a man of about 58, sandy-grey hair, blue eyes, green vest over a cream shirt. No role
  yet. **Proposed:** the person at Lakewalk Realty whose dog Penny is walked at Level 17. Asset 74012689022922.

## Julie's library for later characters: 68 soft-3D portraits (found 2026-12-27)

Julie, verbatim: "i have so many future customer portraits already made in customers/ new customer/ future customers". The folder is
`customers/New Customers/Future Customers/`: 68 files, `npc_exp_001_whitaker.png` to `npc_exp_070_choi.png` (11 and 43 aren't there; 54 is
named `pc_exp_054_holloway.png`). All are the approved soft-3D look on plain grey, and tall (2:3; number 4 is 832 × 1248, the rest 1344 × 2016). **Look here
first before asking Julie for a new portrait.** This is not the retired photorealistic library in Part 2.

- **Cast: Costa (17), Pham (55), and Restaurant Row's four owners, Sterling (33), Nakamura (45), Romano (8) and Marshall (68).** Each one used needs Julie's yes for the role and for the upload, then a square cut from the top of
  the picture, saved in `customers/New Customers/`, and a line in Part 1.
- **Surnames a customer has already,** so these need another name: Bennett (4), Brooks (15), Foster (18), Ellis (19), Chen (38), Dawson (39), Delgado (52).
  Holloway is on two pictures (7 and 54).

**Lakewalk Realty's interior designer: Ms. Costa (approved).** Offered Costa, Lindstrom and Jefferson, Julie, verbatim: "i was thinking costa too"
(2026-12-27). Number 17, `npc_exp_017_costa.png`. Told that a square cut from the top shows only the blazer and collarbone, Julie chose it: "use the one
with no top showing". The file is `customer_costa.png` in `customers/New Customers/` (1344 × 1344, the top of the picture), uploaded the same day.
Asset 97240490811114, reviewed and shown by Roblox.

**Maple Market Westbridge's store manager: Ms. Pham (approved).** Mr. Russo's second store, the corner shop at Willow Crescent; Mr. Russo owns
both. Offered Pham (55), Nakamura (45) and Sterling (33), Julie first said "sterling", then, minutes later, verbatim: "no lets go with pham
becasue sterling could be a cafe if were going to have one in downtown'" (2026-12-27, evening). Number 55, `npc_exp_055_pham.png`. The file is
`customer_pham.png` in `customers/New Customers/`, the square top of the picture. Uploaded the same evening: asset 77925002934929.

**Kept for a downtown café: Ms. Sterling (Julie's idea, same message).** Number 33, `npc_exp_033_sterling.png`; the file is `customer_sterling.png` in
`customers/New Customers/` (1344 × 1344, the top of the picture). Uploaded in the minutes before Julie changed the store to Ms. Pham: asset
130487845825718. Not used in the game until the café is planned and Julie approves the role. The retired "Victoria Sterling" in Part 2 is another
picture and stays retired.

**Restaurant Row's four owners (approved 2026-12-31).** Shown eight of the library's portraits with four picked for the roles, and told that a yes
covers the uploads, Julie, verbatim: "yes i like those 4 you pickd". Each file is the square top of the picture (1344 × 1344), in
`customers/New Customers/`. Not used in the game until Restaurant Row's jobs are.

| Customer | Role | Number | File | Asset |
|---|---|---|---|---|
| Ms. Sterling | Fountain Coffee's owner | 33 | `customer_sterling.png` | 130487845825718 (uploaded 2026-12-27) |
| Ms. Nakamura | Buttercup Bakery's owner | 45 | `customer_nakamura.png` | 113267745946902 (uploaded 2026-12-31) |
| Mr. Romano | Piazza Kitchen's owner | 8 | `customer_romano.png` | 92908787407937 (uploaded 2026-12-31) |
| Mr. Marshall | WB Grill's owner | 68 | `customer_marshall.png` | 135083003886629 (uploaded 2026-12-31) |

# Part 2: RETIRED, the photorealistic library (history only)

> **RETIRED (Julie, 2026-12-19): never upload, use or reuse any portrait in Part 2.**
> - **The rule:** after Roblox moderated one of them, nothing in this library or in
>   `customers/Portrait Uploads/` is uploaded or used anywhere: not in the game, the store page or
>   the trailer.
> - **Asset ids:** every one in Part 2 is retired.
> - **Files:** the upload copies in `customers/Portrait Uploads/` share surnames with current
>   customers (for example `customer_bennett.png`). They are the retired pictures, never the
>   current ones.
> - **Kept:** the Level 11 casting it began (names, roles, businesses) stands, with Julie's soft-3D
>   portraits in Part 1.

## Retired: the old standard

- ~~Photorealistic portraits on a neutral grey background.~~ Replaced by Part 1's soft-3D standard.
- ~~New customers come from this library. Maplewood's original portraits will be swapped for faces
  from it later.~~ Superseded 2026-12-19 (evening): Maplewood keeps its own portraits, and new
  customers get soft-3D portraits Julie makes.

## Retired: the old files and uploads

- **The masters** were once in `customers/New Customers/`. Julie removed them, and that folder now
  holds only Part 1 portraits.
- **The upload copies,** `customers/Portrait Uploads/customer_<surname>.png`, are all retired.
- **Counts:** 84 were found, labelled N1–N30 and Z1–Z54.
- **The 2026-12-19 upload of 11 of them:** 7 went through, and 4 failed with HTTP 403 "User is
  moderated". The moderation cleared the same day, but the whole library was then retired. None of
  its ids is used.

## Retired: the first Level 11 casting (to library faces; names kept, faces replaced)

The casting chose these retired faces. The names, roles and businesses were kept, with Julie's
soft-3D portraits in Part 1 instead. Two names changed then:
- Ms. Laurent became Ms. Moretti;
- Ms. Sullivan became Ms. Vasquez.
| Contact | Business, role | Portrait | Why it fits |
|---|---|---|---|
| Mr. Ortiz | Westbridge Produce, warehouse manager | Z33 | Canvas work jacket; brisk and fair |
| Mrs. Becker | Harvest Foods (formerly Keystone Foods), operations manager | Z53 | Navy blazer and brooch; organised and exacting |
| Ms. Moretti | The Copper Spoon Catering Co., head chef | N10 | Chef's whites |
| Mr. Sawyer | Sawyer Lumber & Building Supply, owner | N12 | Flannel and beard: a straight-talking tradesman |
| Mrs. Chen | Star Laundry, manager | N16 | Neat blazer; calm and precise |
| Ms. Vasquez | Brightwater Linen, dispatch lead | N27 | Work uniform, ponytail; always on the move |
| Ms. Parker | Lakeside Event Rentals, event planner | Z10 | Big smile, bright blouse; cheerful and energetic |
| Mr. Hayes | Junction Freight & Parcel, hub supervisor | Z32 | Glasses, quilted vest; steady and practical |
| Mrs. Bennett | Town Hall, town clerk | N3 | Pearls and cardigan; courteous and careful |
| Mr. Dawson | Westbridge Travel Center, manager | Z37 | Canvas vest over denim: a former long-haul driver |
| Mr. Delgado | Precision Auto Spa, owner | Z35 | Sharp and well kept: a perfectionist about cars |

## Retired: the full photorealistic library (never upload or use any of it)

| ID | File | Look | Character | Business | Role | District | Asset ID | Used | Notes |
|---|---|---|---|---|---|---|---|---|---|
| N1 | `customer_kim.png` | Woman, long dark wavy hair, olive shirt, canvas apron | Mrs. Kim (Maplewood) | | | | | Retired | Realistic remake of Maplewood's Mrs. Kim (9 Birch Ct): reserved for the Maplewood swap |
| N2 | `openart-01-carlos-hernandez_1797653112115_40294954.png` | Man, greying hair, beard, canvas vest, green shirt | Carlos Hernandez (file name) | | | | | Retired |  |
| N3 | `openart-01-evelyn-bennett_1797652587769_ef179f4c.png` | Older woman, grey bob, pearl earrings, cream cardigan | **Mrs. Bennett** | Town Hall | Town clerk | Westbridge: the Commons | Retired: never uploaded | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_bennett.png` |
| N4 | `openart-01-victoria-sterling_1797652712856_357faeac.png` | Woman, blonde waves, black blazer | Victoria Sterling (file name) | | | | | Retired |  |
| N5 | `openart-02-alexander-grant_1797652712890_0e1cba76.png` | Man, close-cropped hair, charcoal suit, white shirt | Alexander Grant (file name) | | | | | Retired | Maplewood already has a Grant (7 Birch Ct): a candidate for that swap, or use another surname |
| N6 | `openart-02-marcus-coleman_1797652587618_c2df33d5.png` | Man, shaved head, grey beard, black polo | Marcus Coleman (file name) | | | | | Retired |  |
| N7 | `openart-02-marisol-vega_1797653112206_13cca0f8.png` | Woman, curly hair, denim work shirt | Marisol Vega (file name) | | | | | Retired |  |
| N8 | `openart-03-olivia-park_1797652712821_e8761405.png` | Woman, glasses, dark bob, burgundy blazer | Olivia Park (file name) | | | | | Retired |  |
| N9 | `openart-03-rafael-santiago_1797653112258_7d9bdfa7.png` | Older man, grey hair, moustache, denim work shirt | Rafael Santiago (file name) | | | | | Retired |  |
| N10 | `openart-03-sofia-moretti_1797652587607_a83232f8.png` | Woman, dark hair pinned up, chef's whites, apron | **Ms. Moretti (was Ms. Laurent)** | The Copper Spoon Catering Co. | Head chef | Westbridge: Commerce Park | `rbxassetid://79358542227196` (retired: not to be used) | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_moretti.png` |
| N11 | `openart-04-daniela-morales_1797653112206_a55eff3a.png` | Woman, dark shoulder-length hair, charcoal blazer, burgundy top | Daniela Morales (file name) | | | | | Retired |  |
| N12 | `openart-04-daniel-sawyer_1797652587766_59b20521.png` | Man, tousled hair, grey beard, green plaid flannel | **Mr. Sawyer** | Sawyer Lumber & Building Supply | Owner | Westbridge: Commerce Park | `rbxassetid://118464197064583` (retired: not to be used) | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_sawyer.png` |
| N13 | `openart-04-malcolm-hayes_1797652712967_f843359d.png` | Man, swept grey hair, grey beard, navy suit and tie | Malcolm Hayes (file name) | | | | | Retired | Its file says Malcolm Hayes, but Hayes is taken (Junction Freight): use another surname |
| N14 | `openart-05-isabella-romano_1797652712960_d4b5b3f0.png` | Woman, auburn curls, rust blouse | Isabella Romano (file name) | | | | | Retired |  |
| N15 | `openart-05-luis-castillo_1797653112345_ca2b65cd.png` | Man, short hair, beard, olive field jacket | Luis Castillo (file name) | | | | | Retired |  |
| N16 | `openart-05-natalie-chen_1797652587573_7114dac2.png` | Woman, black bob, cream blazer, sage blouse | **Mrs. Chen** | Star Laundry | Manager | Westbridge: Commerce Park | `rbxassetid://78379222132775` (retired: not to be used) | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_chen.png` |
| N17 | `openart-06-carmen-navarro_1797653112118_3fa29435.png` | Woman, brown bob, cream blazer | Carmen Navarro (file name) | | | | | Retired |  |
| N18 | `openart-06-derek-sullivan_1797652712874_ea5a609d.png` | Man, reddish-brown hair, beard, tan canvas jacket | Derek Sullivan (file name) | | | | | Retired | Its file says Derek Sullivan; the surname is free again since Brightwater's contact is now Ms. Vasquez |
| N19 | `openart-06-gabriel-mendoza_1797652587657_83a4ca6e.png` | Man, dark hair, stubble, green polo | Gabriel Mendoza (file name) | | | | | Retired |  |
| N20 | `openart-07-darius-mitchell_1797653112110_21955fdb.png` | Man, short hair, beard, blue work shirt with dark panels | Darius Mitchell (file name) | | | | | Retired |  |
| N21 | `openart-07-jasmine-patel_1797652712867_a497d2ae.png` | Woman, long dark hair, green blazer | Jasmine Patel (file name) | | | | | Retired |  |
| N22 | `openart-07-rebecca-mitchell_1797652587677_348ba046.png` | Woman, auburn waves, navy blazer, white shirt | Rebecca Mitchell (file name) | | | | | Retired |  |
| N23 | `openart-08-frank-donovan_1797652587421_633dbd27.png` | Older man, grey hair, moustache, light-blue work shirt | Frank Donovan (file name) | | | | | Retired |  |
| N24 | `openart-08-tiana-brooks_1797653112119_dec9833d.png` | Woman, curly hair up, dark jacket, blue shirt | Tiana Brooks (file name) | | | | | Retired | Maplewood already has a Brooks (18 Oak Ln): a candidate for that swap, or use another surname |
| N25 | `openart-08-vincent-rossi_1797652712882_8cca7a44.png` | Man, greying hair, navy blazer, dark shirt | Vincent Rossi (file name) | | | | | Retired |  |
| N26 | `openart-09-amelia-brooks_1797652588255_477891fd.png` | Woman, blonde side braid, overalls | Amelia Brooks (file name) | | | | | Retired | Maplewood already has a Brooks (18 Oak Ln): a candidate for that swap, or use another surname |
| N27 | `openart-09-elena-vasquez_1797652712930_a8175f50.png` | Woman, dark ponytail, dark work shirt with blue panels | **Ms. Vasquez (was Ms. Sullivan)** | Brightwater Linen | Dispatch lead | Westbridge: Commerce Park | `rbxassetid://113856989870421` (retired: not to be used) | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_vasquez.png` |
| N28 | `openart-09-patrick-oconnor_1797653112173_cd61b4ed.png` | Older man, red-grey beard, plaid shirt, brown vest | Patrick O'Connor (file name) | | | | | Retired |  |
| N29 | `openart-10-ingrid-fischer_1797653112189_2b6ae354.png` | Woman, glasses, blonde bob, green blazer | Ingrid Fischer (file name) | | | | | Retired |  |
| N30 | `openart-10-theodore-whitmore_1797652712822_83ebc17b.png` | Older man, white hair and beard, tweed jacket | Theodore Whitmore (file name) | | | | | Retired |  |
| Z1 | `openart-gpt-image-2-6-sunburst-edit-1_1797652911726_0c599ade.png` | Woman, long box braids, cream blazer | — | | | | | Retired |  |
| Z2 | `openart-gpt-image-2-6-sunburst-edit-1_1797652911810_a96cac50.png` | Man, shaved head, grey beard, navy suit, burgundy tie | — | | | | | Retired |  |
| Z3 | `openart-gpt-image-2-6-sunburst-edit-1_1797652912325_84f98d92.png` | Man, dark curly hair, stubble, leather apron | — | | | | | Retired |  |
| Z4 | `openart-gpt-image-2-6-sunburst-edit-1_1797652912634_b4d78845.png` | Woman, auburn hair up, cream blouse, denim apron | — | | | | | Retired |  |
| Z5 | `openart-gpt-image-2-6-sunburst-edit-1_1797652913485_4a6b04d3.png` | Woman, curly updo, emerald satin blouse | — | | | | | Retired |  |
| Z6 | `openart-gpt-image-2-6-sunburst-edit-1_1797652914832_7aa2d346.png` | Older man, grey hair and beard, tan sweater | — | | | | | Retired |  |
| Z7 | `openart-gpt-image-2-6-sunburst-edit-1_1797652916243_689fcc6d.png` | Man, beard, maroon shirt, black apron | — | | | | | Retired |  |
| Z8 | `openart-gpt-image-2-6-sunburst-edit-1_1797652916751_7f1a13fa.png` | Woman, braided updo, royal-blue blazer | — | | | | | Retired |  |
| Z9 | `openart-gpt-image-2-6-sunburst-edit-1_1797652918230_4a04a5d9.png` | Woman, grey-streaked dark hair, sage wrap top | — | | | | | Retired |  |
| Z10 | `openart-gpt-image-2-6-sunburst-edit-1_1797652919247_6b68c571.png` | Woman, big curly hair, pink blouse, gold hoops | **Ms. Parker** | Lakeside Event Rentals | Event planner | Westbridge: Commerce Park | `rbxassetid://84438695880803` (retired: not to be used) | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_parker.png` |
| Z11 | `openart-gpt-image-2-6-sunburst-edit-1_1797653217121_e13eb565.png` | Man, beard, grey hoodie, white tee | — | | | | | Retired |  |
| Z12 | `openart-gpt-image-2-6-sunburst-edit-1_1797653217947_de3ba795.png` | Young man, wavy blond hair, navy sweater | — | | | | | Retired |  |
| Z13 | `openart-gpt-image-2-6-sunburst-edit-1_1797653221162_a54ac8ac.png` | Woman, short grey-black curls, burgundy cardigan | — | | | | | Retired |  |
| Z14 | `openart-gpt-image-2-6-sunburst-edit-1_1797653221616_94442def.png` | Man, glasses, greying hair, teal shirt | — | | | | | Retired |  |
| Z15 | `openart-gpt-image-2-6-sunburst-edit-1_1797653222267_131f72b6.png` | Woman, black bob, cream blouse | — | | | | | Retired |  |
| Z16 | `openart-gpt-image-2-6-sunburst-edit-1_1797653223020_f0f1b485.png` | Older man, grey hair, moustache, red plaid flannel | — | | | | | Retired |  |
| Z17 | `openart-gpt-image-2-6-sunburst-edit-1_1797653223585_19b9f5a0.png` | Older woman, grey curls, coral cardigan | — | | | | | Retired |  |
| Z18 | `openart-gpt-image-2-6-sunburst-edit-1_1797653224318_65f9b0f1.png` | Woman, dark curly hair, pink blouse | — | | | | | Retired |  |
| Z19 | `openart-gpt-image-2-6-sunburst-edit-1_1797653224908_8f265761.png` | Older woman, white curls, glasses, lilac cardigan | — | | | | | Retired |  |
| Z20 | `openart-gpt-image-2-6-sunburst-edit-1_1797653225701_540aeb7a.png` | Woman, curly hair, sage sweater | — | | | | | Retired |  |
| Z21 | `openart-gpt-image-2-6-sunburst-edit-1_1797653365203_ceece581.png` | Man, short hair, navy quarter-zip | — | | | | | Retired |  |
| Z22 | `openart-gpt-image-2-6-sunburst-edit-1_1797653366542_fcda5384.png` | Man, locs tied back, beard, dark green shirt | — | | | | | Retired |  |
| Z23 | `openart-gpt-image-2-6-sunburst-edit-1_1797653366632_ece69ded.png` | Older woman, silver-blonde waves, camel sweater, pearls | — | | | | | Retired |  |
| Z24 | `openart-gpt-image-2-6-sunburst-edit-1_1797653367233_50ce9393.png` | Young man, curly red hair, round glasses, rust shirt | — | | | | | Retired |  |
| Z25 | `openart-gpt-image-2-6-sunburst-edit-1_1797653368050_293b74e4.png` | Older woman, white curls, glasses, plum cardigan | — | | | | | Retired |  |
| Z26 | `openart-gpt-image-2-6-sunburst-edit-1_1797653368060_e9eea553.png` | Woman, long curly hair, lilac top | — | | | | | Retired |  |
| Z27 | `openart-gpt-image-2-6-sunburst-edit-1_1797653368120_4bc6880e.png` | Woman, brown side braid, striped top | — | | | | | Retired |  |
| Z28 | `openart-gpt-image-2-6-sunburst-edit-1_1797653368919_43657fbe.png` | Man, dark hair, denim shirt | — | | | | | Retired |  |
| Z29 | `openart-gpt-image-2-6-sunburst-edit-1_1797653369436_2f7f3b49.png` | Older man, white hair and beard, mustard sweater | — | | | | | Retired |  |
| Z30 | `openart-gpt-image-2-6-sunburst-edit-1_1797653480430_c7a929dd.png` | Woman, dark hair, burgundy blazer | — | | | | | Retired |  |
| Z31 | `openart-gpt-image-2-6-sunburst-edit-1_1797653480852_8acad432.png` | Woman, red ponytail, green quilted vest | — | | | | | Retired |  |
| Z32 | `openart-gpt-image-2-6-sunburst-edit-1_1797653483823_d2091fa5.png` | Man, glasses, grey beard, navy quilted vest | **Mr. Hayes** | Junction Freight & Parcel | Hub supervisor | Westbridge: Commerce Park | Retired: never uploaded | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_hayes.png` |
| Z33 | `openart-gpt-image-2-6-sunburst-edit-1_1797653484021_366b11bc.png` | Man, grey beard, tan canvas jacket, olive shirt | **Mr. Ortiz** | Westbridge Produce | Warehouse manager | Westbridge: Commerce Park | `rbxassetid://135328507045287` (retired: not to be used) | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_ortiz.png` |
| Z34 | `openart-gpt-image-2-6-sunburst-edit-1_1797653484267_c74be540.png` | Woman, long dark braid, canvas apron | — | | | | | Retired |  |
| Z35 | `openart-gpt-image-2-6-sunburst-edit-1_1797653485137_758f2a0d.png` | Man, salt-and-pepper hair, stubble, dark grey shirt | **Mr. Delgado** | Precision Auto Spa | Owner | Westbridge: Motor Row | Retired: never uploaded | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_delgado.png` |
| Z36 | `openart-gpt-image-2-6-sunburst-edit-1_1797653485749_974802ac.png` | Woman, locs, royal-blue blazer | — | | | | | Retired |  |
| Z37 | `openart-gpt-image-2-6-sunburst-edit-1_1797653486200_0f53cfbc.png` | Older man, grey beard, brown canvas vest, denim shirt | **Mr. Dawson** | Westbridge Travel Center | Manager | Westbridge: Motor Row | Retired: never uploaded | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_dawson.png` |
| Z38 | `openart-gpt-image-2-6-sunburst-edit-1_1797653486918_44232251.png` | Man, dark hair, beard, red plaid shirt | — | | | | | Retired |  |
| Z39 | `openart-gpt-image-2-6-sunburst-edit-1_1797653488456_af2cd2e3.png` | Older man, grey hair, moustache, dark work shirt | — | | | | | Retired |  |
| Z40 | `openart-gpt-image-2-6-sunburst-edit-1_1797653678769_4f785620.png` | Woman, wavy brown hair, cream blazer | — | | | | | Retired |  |
| Z41 | `openart-gpt-image-2-6-sunburst-edit-1_1797653680928_b8288666.png` | Man, grey hair, charcoal suit, green tie | — | | | | | Retired |  |
| Z42 | `openart-gpt-image-2-6-sunburst-edit-1_1797653682145_b33e7932.png` | Man, beard, navy blazer, light-blue shirt | — | | | | | Retired |  |
| Z43 | `openart-gpt-image-2-6-sunburst-edit-1_1797653683301_4fc51e37.png` | Woman, grey-black curls, glasses, white lab coat | — | | | | | Retired |  |
| Z44 | `openart-gpt-image-2-6-sunburst-edit-1_1797653683372_22949df8.png` | Woman, curly hair, burgundy blazer | — | | | | | Retired |  |
| Z45 | `openart-gpt-image-2-6-sunburst-edit-1_1797653683672_22863352.png` | Man, dark hair, navy blazer, black tee | — | | | | | Retired |  |
| Z46 | `openart-gpt-image-2-6-sunburst-edit-1_1797653684383_e4a3bb61.png` | Older man, white hair, short beard, tweed jacket | — | | | | | Retired |  |
| Z47 | `openart-gpt-image-2-6-sunburst-edit-1_1797653684458_d614c407.png` | Man, wavy brown hair, tan blazer | — | | | | | Retired |  |
| Z48 | `openart-gpt-image-2-6-sunburst-edit-1_1797653684821_b58fffa7.png` | Woman, long locs, purple blazer | — | | | | | Retired |  |
| Z49 | `openart-gpt-image-2-6-sunburst-edit-1_1797653685518_2234c51b.png` | Woman, long dark hair, green blazer | — | | | | | Retired |  |
| Z50 | `openart-gpt-image-2-6-sunburst-edit-1_1797653766953_63bb02b8.png` | Woman, curly hair, plum blazer | — | | | | | Retired |  |
| Z51 | `openart-gpt-image-2-6-sunburst-edit-1_1797653767205_2413891e.png` | Man, grey hair, goatee, black suit, burgundy tie | — | | | | | Retired |  |
| Z52 | `openart-gpt-image-2-6-sunburst-edit-1_1797653767425_eb8aa049.png` | Man, beard, green cardigan, blue shirt | — | | | | | Retired |  |
| Z53 | `openart-gpt-image-2-6-sunburst-edit-1_1797653769004_b4da82a4.png` | Older woman, silver-blonde hair, navy blazer, brooch | **Mrs. Becker** | Keystone Foods | Operations manager | Westbridge: Commerce Park | `rbxassetid://87782083957068` (retired: not to be used) | Retired (was cast for Level 11) | Upload copy `Portrait Uploads/customer_becker.png` |
| Z54 | `openart-image_1797653531303_d15aeb4d_1797653531413_d639f1f6.png` | Woman, dark shoulder-length hair, cream cardigan | — | | | | | Retired |  |
