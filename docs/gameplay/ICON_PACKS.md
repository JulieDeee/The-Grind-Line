# Icon packs: what to make, and how they work in the game

Julie's decision (2026-12-19, late): icon packs are sold in the phone, and she makes their art.
Department 12 (UI/UX & Phone) builds the shop and the switch. This page says what a pack is and
which files to make.

## The 13 packs and their prices (Julie, 2026-12-20)

Her prices replace the first "20 Robux" for every pack. Every pack is available as soon as Shopping
opens. **That is Level 2 for now** (Julie, 2026-12-20: "Level 2 is fine"), since Shopping still
unlocks at Level 2. It becomes Level 1 when the Shopping redesign moves Shopping there.

| Pack | Price |
|---|---|
| Sugar Pop | Free |
| Retro Remix | Free |
| Wild Terrain | Free |
| Coastal Escape | $300 game cash |
| Botanical Bliss | $300 game cash |
| Street Edition | $400 game cash |
| Pixel Overdrive | $500 game cash |
| Turbo X | $750 game cash |
| Neon Nights | 10 Robux |
| Cosmic Dreams | 10 Robux |
| Midnight Carbon | 10 Robux |
| Rose Gold Society (was Champagne Society) | 15 Robux |
| Royal Prestige | 20 Robux |

- **Free** packs are owned by everyone. **Game cash** packs are bought in the shop the way Cash
  wallpapers are. **Robux** packs each get a developer product at the price above, made once the art
  has passed the checks.
- Robux purchases wait for Julie's purchase-test decision (approval request E).

## The second 10 packs (Julie, 2026-12-20)

Julie added 10 more collections to `assets/Icon Packs/` with her proposed prices. She wants more free
and game-cash packs, so players personalize their phones early.

| Pack | Price |
|---|---|
| Comic Rush | Free |
| Matcha Mood | Free |
| Sunset Boulevard | $300 game cash |
| Arctic Frost | $400 game cash |
| Heavy Duty | $500 game cash |
| Blueprint | $500 game cash |
| Holo Wave | 10 Robux |
| Moonlight Club | 10 Robux |
| Heritage Club | 15 Robux |
| Emerald Empire | 20 Robux |

- With them, the shop has Standard and 5 free packs, 9 for game cash and 9 for Robux.
- **Sliced (2026-12-20)** with `tools/iconpacks/Slice-IconPacks.ps1`, in the same sheet layout. The
  Moonlight Club sheet's file is named `monlightclub_grindline.png`; the pack's id is `MoonlightClub`.
- **Checked (2026-12-20):** every icon, and at full size the 10 cars and the 10 wallet cards. There
  are no words, numbers, logos, badges or faces.
  - Some cars have a luxury or truck look (Emerald Empire, Heritage Club, Heavy Duty, Blueprint), but
    none carries a maker's badge, lettering or mascot. Their emblems are the pack's own: a gem, a
    crescent moon, or an abstract gold ornament (Heritage Club). That's the same rule the first 13
    passed.
- **Uploaded in slot 12q (2026-12-20):** all 110 icons, 11 per pack, in the same way as the first
  13 (below). Moderation approved every one, and none was refused. The 10 gears are kept back.
- **In the game:** Config/IconPacks lists all 23 with these ids, and Shopping › Phone Studio shows
  them. Their four Robux developer products aren't made: Julie's "Not yet" (2026-12-20). All the
  Robux products are made before publishing (see the products section below).

## What a pack is

- A full set of the phone's **11 app icons** in one style.
- It changes the look of the icons only: every app, its unlock level and its badges stay the same.
- **Free, or bought once and kept for good,** like a wallpaper.

## Where it's sold

- **Shopping › Phone Studio**, on its **Icon packs** tab beside the Wallpapers tab (two tabs since
  2026-12-21, when Julie moved the wallpapers into Phone Studio).
- **Loading (Julie, 2026-12-21: "it took awhile for the icon packs to load"):** each icon is one
  small copy (150 x 150), the same on the list, on a pack's own page and on the home screen, so it's
  fetched once. A few seconds after joining (8), the phone fetches every pack's icons quietly in
  the background, 6 at a time, in the list's order: the pack in use, then each pack's row (Free,
  Buy with cash, Robux), then the rest of each pack's icons. An icon still on its way shows as a
  soft grey tile, not a gap. (`PackView.preloadList`, `IconPackApp`.)
- Each pack shows its name, a preview of its icons, and its price: "Free", the cash price, or the
  Robux price with the Robux icon.
- A Robux pack is bought through Roblox's own purchase window (one developer product per pack).
  - Purchases wait for Julie's purchase-test decision (approval request E). Until then, nobody taps
    Buy.

## How the 13 packs arrived (2026-12-20)

- **One sheet per pack** in `assets/Icon Packs/`, 1792 × 1344 PNG, named like
  `neonnights_Grindline.png`.
- Each sheet is a **4 × 3 grid** of rounded tiles, all 13 in this order:
  - row 1: Grind Line, Wallet, Maps, Contacts;
  - row 2: Shopping, Garage, Inventory, Community;
  - row 3: Skills, a gear (no app has it yet), Home, Messages.
- **Slicing:** `tools/iconpacks/Slice-IconPacks.ps1` finds each tile from the gaps between them. It
  crops a square inside the drawn rounded corners and rim, and saves it at 512 × 512 as
  `assets/Icon Packs/sliced/<Pack>/<Pack>_<App>.png`.
  - 156 icons in all. The gear is saved as `<Pack>_Settings.png` for a future Settings app. It isn't
    uploaded until an app uses it.
  - Neither the sheets nor the sliced icons go into git, as with `wallpapers/`.
- **Checked (2026-12-20):** every sheet, and the slices at full size where a brand could hide (the
  cars, Turbo X's tyres and brake parts). There are no words, numbers, logos, badges or faces. The
  people are plain figures, and the cars have no badges.
- The sheet layout works too. A future pack can come as a sheet in the same order or as the 11 files
  below.

## Uploaded to Roblox (2026-12-20)

- **All 143 icons are uploaded,** 11 per pack, in slot 12a. Moderation approved every one, and none
  was refused. Julie approved the upload folder in Studio first.
  - Order: Sugar Pop first, with all 11 checked, then the other 12 packs one at a time.
  - **The gear (`<Pack>_Settings.png`) is kept back,** so none of the 13 gears is uploaded.
- **How:** Open Cloud's Assets API, as Image assets owned by Julie's account. Each asset is named
  "Icon pack <Pack> - <App>", with the description "A phone app icon for The Grind Line." Each
  upload's result was read back with its moderation state.
- **Rose Gold Society (Julie renamed it from Champagne Society on 2026-12-20):** Roblox's text filter
  hid the names of its 11 images (they show as "####"); only the word "Champagne" was filtered.
  - The pictures themselves were approved. They're rose-gold metal on marble and satin, with no
    bottles or glasses. Julie kept the artwork and the price of 15 Robux.
  - The 11 uploaded images stay as they are (Julie: "no additional uploads are necessary"). Its
    files on disk keep the old name, `assets\Icon Packs\sliced\ChampagneSociety\ChampagneSociety_<App>.png`;
    in the game the pack's id is `RoseGoldSociety`.
- **The 13 gears** (`<Pack>_Settings.png`) stay in the creative asset library for later use, not
  uploaded (Julie, 2026-12-20).
- **In the game since slot 12q:** Config/IconPacks reads these ids, and Shopping › Phone Studio
  shows the packs. The upload log is in Department 12's scratchpad; this list is the record.

The image ids, by pack (`rbxassetid://` + the number). The Business icons were uploaded on 2026-12-31 (Julie: "yes upload all and
match the plain one"), all approved by moderation, for the Level 17 app that isn't in the game yet:

- **Sugar Pop** (`SugarPop`): Grind Line 119065269432647, Wallet 103051933664312, Maps 140290551161155, Contacts 88383447862015, Shopping 127891621644048, Inventory 84106142319434, Home 130787969934487, Community 119767195547476, Messages 95503550405686, Garage 84657220973621, Skills 137342841081762, Business 97786717630909
- **Retro Remix** (`RetroRemix`): Grind Line 112848397931086, Wallet 97787704749116, Maps 97345987364523, Contacts 94494553081979, Shopping 127725057449307, Inventory 135303382612232, Home 133225885674046, Community 94003158604097, Messages 125180281198298, Garage 133956126197881, Skills 101783984422421, Business 115134440189317
- **Wild Terrain** (`WildTerrain`): Grind Line 119160929273329, Wallet 71025753146657, Maps 115986282329934, Contacts 126164682895327, Shopping 85794118844616, Inventory 91692466531826, Home 115174966935965, Community 114068294683049, Messages 107692026997649, Garage 83361189744316, Skills 95825540657941, Business 126533859953202
- **Coastal Escape** (`CoastalEscape`): Grind Line 92046730211573, Wallet 102396272877046, Maps 113838907700121, Contacts 77916806700339, Shopping 78203765451818, Inventory 122755585027184, Home 118632436869681, Community 97040360052001, Messages 140058971197288, Garage 71603328851736, Skills 93607141787633, Business 110344529102891
- **Botanical Bliss** (`BotanicalBliss`): Grind Line 134111827716040, Wallet 134899842604240, Maps 99234735468465, Contacts 74652293003029, Shopping 96035522362315, Inventory 99767142820088, Home 129720501158069, Community 79047540846592, Messages 99385004690282, Garage 104708569185561, Skills 85030377512937, Business 136387282074755
- **Street Edition** (`StreetEdition`): Grind Line 100834454446404, Wallet 82568034900638, Maps 115489638108206, Contacts 104495753841658, Shopping 117312571898219, Inventory 114612994931818, Home 86593552369551, Community 85291789445544, Messages 111341405771851, Garage 78346444058191, Skills 117012937976547, Business 86725141846695
- **Pixel Overdrive** (`PixelOverdrive`): Grind Line 126012451964721, Wallet 110296874281357, Maps 121478167931457, Contacts 111741153092753, Shopping 77606048726071, Inventory 84165795579395, Home 77603396502017, Community 108076287141384, Messages 139745857024978, Garage 100916519279328, Skills 91736936848267, Business 114196503280154
- **Turbo X** (`TurboX`): Grind Line 76439684721332, Wallet 116810335686107, Maps 94358741908132, Contacts 106861472583091, Shopping 137693178487237, Inventory 80702819960287, Home 126726886416727, Community 133101284021397, Messages 84865587201009, Garage 88928565649471, Skills 130035640794015, Business 81143403243913
- **Neon Nights** (`NeonNights`): Grind Line 136950228258991, Wallet 96099245735046, Maps 122897094151155, Contacts 96748072432801, Shopping 88301812230307, Inventory 121712685113455, Home 102647277006630, Community 129980992621927, Messages 90837377017147, Garage 91068557417735, Skills 93285973744783, Business 137616456388683
- **Cosmic Dreams** (`CosmicDreams`): Grind Line 85462660392298, Wallet 138405089342186, Maps 139732931450422, Contacts 136254002798689, Shopping 115929185371941, Inventory 101430315516207, Home 104058541698911, Community 124581894091792, Messages 106335358406440, Garage 128483088606280, Skills 95165874276779, Business 76629100051999
- **Midnight Carbon** (`MidnightCarbon`): Grind Line 105730654865421, Wallet 76582562756100, Maps 135986014437808, Contacts 126683889969137, Shopping 127824882881122, Inventory 86227196595842, Home 104411798465269, Community 79895338953361, Messages 91347818636098, Garage 134888238717721, Skills 100340917512082, Business 124986892380313
- **Rose Gold Society** (`RoseGoldSociety`; files `ChampagneSociety`): Grind Line 117700983106988, Wallet 91130805362403, Maps 133123237620877, Contacts 133805887608549, Shopping 113501284903440, Inventory 72570658773711, Home 111171220567633, Community 104687749066062, Messages 103999305940420, Garage 78207106837700, Skills 104380569179012, Business 124039125131837
- **Royal Prestige** (`RoyalPrestige`): Grind Line 97550825930452, Wallet 96375438664147, Maps 126602170260396, Contacts 79802375370153, Shopping 105525415158535, Inventory 115962502874880, Home 135117206816143, Community 81193232061724, Messages 75792268945171, Garage 92015730586502, Skills 115017705475468, Business 137704708600984

The 10 newer packs (uploaded in slot 12q, 2026-12-20):

- **Comic Rush** (`ComicRush`): Grind Line 81177506663094, Wallet 76449204237123, Maps 92558454598257, Contacts 125660537160279, Shopping 73271604038050, Inventory 89703968267277, Home 126343213048993, Community 98813278219660, Messages 115502607998294, Garage 139075930555695, Skills 88205637612846, Business 80861290957838
- **Matcha Mood** (`MatchaMood`): Grind Line 134160426152044, Wallet 77257474290506, Maps 128411625256880, Contacts 92754350388895, Shopping 102000737912293, Inventory 117637158232937, Home 76862508928620, Community 79930414237312, Messages 80726719242070, Garage 74958525434577, Skills 131382860635153, Business 98099112799928
- **Sunset Boulevard** (`SunsetBoulevard`): Grind Line 88594355018084, Wallet 134070367596693, Maps 94524936837083, Contacts 111573472653554, Shopping 92170576762702, Inventory 74724543174945, Home 138062622701520, Community 119134112058796, Messages 126801676367489, Garage 111588913676654, Skills 82099324494109, Business 137823735111500
- **Arctic Frost** (`ArcticFrost`): Grind Line 123962711362136, Wallet 87923830722702, Maps 77510688403888, Contacts 72453183576910, Shopping 93432737078175, Inventory 121154898975396, Home 108101942228734, Community 87160711234783, Messages 81036233236390, Garage 116243714582608, Skills 106642501267137, Business 90646246828912
- **Heavy Duty** (`HeavyDuty`): Grind Line 110502055923878, Wallet 86481248998694, Maps 124309282410269, Contacts 94428227783846, Shopping 76664107594776, Inventory 73142924341336, Home 90490655414572, Community 100042497154969, Messages 97129468272044, Garage 126758429475279, Skills 85036819342763, Business 116811096484709
- **Blueprint** (`Blueprint`): Grind Line 102432793749045, Wallet 133811770622571, Maps 130355719149022, Contacts 139144396706463, Shopping 92885435899853, Inventory 93538613053050, Home 99309155506043, Community 100047877912813, Messages 131128707933133, Garage 110223566152168, Skills 101530527132641, Business 134116763814074
- **Holo Wave** (`HoloWave`): Grind Line 89677229114222, Wallet 139033128379639, Maps 108163445765707, Contacts 77491008039651, Shopping 130388021364901, Inventory 118251001712029, Home 109861257064485, Community 81648165369068, Messages 76453023061719, Garage 133529726870237, Skills 76318886429379, Business 75984929079142
- **Moonlight Club** (`MoonlightClub`): Grind Line 109523004232724, Wallet 86546497252949, Maps 78166988076134, Contacts 128250709316493, Shopping 71215462559321, Inventory 118175467106539, Home 73710794040667, Community 96665647554630, Messages 90213675210913, Garage 85329458987153, Skills 124189254032035, Business 89690338383948
- **Heritage Club** (`HeritageClub`): Grind Line 117733372905508, Wallet 81413748366135, Maps 79713868605692, Contacts 110137326080751, Shopping 130904971208026, Inventory 105584713019565, Home 87234685432374, Community 139425210978066, Messages 93931183724022, Garage 139298035591086, Skills 117846295336046, Business 114386896691163
- **Emerald Empire** (`EmeraldEmpire`): Grind Line 125533140354147, Wallet 106478905547653, Maps 122828970743248, Contacts 124708008988613, Shopping 135846158169395, Inventory 76788776226858, Home 130795282715884, Community 129810791479115, Messages 131607745539955, Garage 107749470989898, Skills 93820605653883, Business 87088744518077

Standard's own icons (Julie approved them on 2026-12-18) were uploaded in slot 12l on 2026-12-20, all
approved by moderation. They go into Config/IconPacks with step 2, and the test that checks the list
above will then check them too:

| App | Image id |
|---|---|
| Grind Line | 136981978853556 |
| Wallet | 102217446772101 |
| Maps | 90923495367236 |
| Contacts | 97408585288429 |
| Shopping | 94911313841092 |
| Inventory | 116458525510924 |
| Home | 121043484350385 |
| Community | 136460172666528 |
| Messages | 92368208224827 |
| Garage | 133183515732881 |
| Skills | 95496196884562 |

Business has no Standard icon yet: it's drawn (`tools/iconpacks/standard-icons.js`), and Julie sees it before it's uploaded.

## The five Robux developer products (Julie approved them on 2026-12-20)

- **Not made yet.** In slot 12l, Open Cloud could only reach the experience open in Studio (Grind
  Line Test). The Grind Line answered 403 "Resources not authorized", and no permission was changed.
  - **When:** before publishing, in whichever experience is published (Julie, 2026-12-20: she hasn't
    decided whether The Grind Line or Grind Line Test becomes the main one). It's on the roadmap's
    pre-launch checklist.
  - The four newer Robux packs (Holo Wave and Moonlight Club at 10, Heritage Club at 15, Emerald
    Empire at 20) get theirs then too, with the same name and description pattern; Julie's "Not
    yet" (2026-12-20) holds until then.

| Product name | Price | Description | Picture |
|---|---|---|---|
| Neon Nights icon pack | 10 Robux | Phone app icons for The Grind Line. | `assets\Icon Packs\sliced\NeonNights\NeonNights_GrindLine.png` |
| Cosmic Dreams icon pack | 10 Robux | Phone app icons for The Grind Line. | `assets\Icon Packs\sliced\CosmicDreams\CosmicDreams_GrindLine.png` |
| Midnight Carbon icon pack | 10 Robux | Phone app icons for The Grind Line. | `assets\Icon Packs\sliced\MidnightCarbon\MidnightCarbon_GrindLine.png` |
| Rose Gold Society icon pack | 15 Robux | Phone app icons for The Grind Line. | `assets\Icon Packs\sliced\ChampagneSociety\ChampagneSociety_GrindLine.png` |
| Royal Prestige icon pack | 20 Robux | Phone app icons for The Grind Line. | `assets\Icon Packs\sliced\RoyalPrestige\RoyalPrestige_GrindLine.png` |

- **Recommended: make them off sale** ("Item for sale" off) at their prices. Developer products can't
  be deleted, and Julie wants purchases disabled until purchase testing is approved. The game's own
  switch is off as well: `Config/IconPacks.ROBUX_ON_SALE = false` means Buy on a Robux pack opens no
  Roblox window, whatever products exist. When Julie approves purchase testing, both go on.
- Each product's id goes into `PRODUCTS` in `Config/IconPacks`, with its own Studio turn and test run.

## The files to make for each pack

**11 pictures**, one per app, plus an optional cover.

| App | File name | Usual symbol |
|---|---|---|
| Grind Line | `<Pack>_GrindLine.png` | a phone handset |
| Wallet | `<Pack>_Wallet.png` | a wallet |
| Maps | `<Pack>_Maps.png` | a map with a pin |
| Contacts | `<Pack>_Contacts.png` | a person |
| Shopping | `<Pack>_Shopping.png` | a shopping bag |
| Inventory | `<Pack>_Inventory.png` | a box |
| Home | `<Pack>_Home.png` | a house |
| Community | `<Pack>_Community.png` | a group of people |
| Messages | `<Pack>_Messages.png` | a speech bubble |
| Garage | `<Pack>_Garage.png` | a garage door |
| Skills | `<Pack>_Skills.png` | a graduation cap |
| (optional) cover | `<Pack>_Cover.png` | the pack's shop picture |

- **`<Pack>`** is the pack's name in one word with capitals, no spaces: for example
  `NeonNights_GrindLine.png`. Its name as players see it ("Neon Nights") goes in a short note, or in
  a message to Department 12.
- **Size:** 512 × 512 pixels, square, PNG.
- **Fill the whole square**, background included, edge to edge.
  - Don't round the corners: the phone rounds every icon the same way.
  - Keep the symbol inside the middle 80%, because the corners are cut off.
- **Simple and bold.** Each icon is drawn as small as 22 pixels (in an app's header) and about 60 on
  the home screen.
- **Keep each app's usual symbol** (the table above) and change the style. Players then still find
  their apps.
- **None of these** (Roblox moderation and the game's own rules): words, letters or numbers; logos or
  brand designs; real people's faces.
- **The cover is optional.** Without one, Department 12 makes the shop picture and the developer
  product's icon from four of the pack's own icons.

## How to hand them over

- **Easiest:** put each pack's files in its own folder in the project, `iconpacks/new/<Pack>/`.
  1. Department 12 looks at every picture first (text, logos, faces).
  2. Department 12 uploads them through Studio, and checks that Roblox's moderation has approved each
     one.
  3. Department 12 adds the pack to the game.
- **Or**, if Julie uploads them herself on Roblox (Creator Hub › Images), she sends the 11 image IDs
  with their app names. They're checked the same way.
- **Then a Robux pack's developer product is made at its price,** in the place switch to The Grind
  Line (Executive Development gives the window).

## How a player uses one

- In **Phone Studio › Icon packs**, **Standard** is always first: free, owned by everyone.
- After buying a pack, the player taps **Use**. All 11 icons change at once: the home screen, the
  dock, the bigger phone, and the app headers.
- Locked apps still show dimmed, with the lock and the level that opens them. Badges show as usual.
- **To switch back:** tap **Use** on Standard, at any time, free. Bought packs stay owned and can be
  used again later.
- If a pack has no icon for an app (one added to the game later), that app shows its standard icon.
- **Which pack is in use, and which are owned,** is saved with the player's phone settings, the way
  wallpapers are. It's new saved data, so Gameplay reviews it first (Julie's approved rule). It's kept
  in the save, never as a Player attribute.
  - The proposed table is `IconPacks = { Current = "", Owned = {}, Receipts = {} }`, the same shape as
    `Wallpapers`. It's added through Reconcile's defaults, so there's no save-format change. Free
    packs aren't stored: everyone owns them. Cash and Robux packs go in `Owned`; Robux receipts go in
    `Receipts`.
  - **Gameplay reviewed it (2026-12-20): safe, with one must-fix and some conditions.**
  - **Julie approved it (2026-12-20, decision 9):** "Proceed with the Icon Pack save structure,
    including active selection, permanent ownership and Robux receipt handling." She asked for the
    shared receipt handler, protected existing saves, and checks of persistence, duplicate receipts,
    older saves and the player-data attribute limits; all 13 packs from Level 1 at their approved
    prices (Level 2 for now, with Shopping: see the top of this page). Department 12 builds it with
    Gameplay, and QA tests it.
  - **Built on disk (2026-12-20, branch `phone/iconpacks`), for Gameplay's review:**
    - `Config/IconPacks`: Standard and the 13 packs at Julie's prices, with the 143 uploaded ids
      (checked against this page by a test). `IconPacks.icon(pack, app)` is the one lookup the phone
      uses; a missing icon falls back to Standard's.
    - `Data/WallpaperSave` takes the table's name: `WallpaperSave.forTable("IconPacks", { useOnBuy =
      false })`. The wallpapers' own rules are unchanged (the module is still the Wallpapers table).
    - `IconPackService`: `IconPackAction` ("Use", "Buy"), `GetIconPacks` and `IconPackUpdate`. A Cash
      purchase is one update with the Wallet entry ("Icon Pack Purchase: <name>"). A Robux pack with
      no developer product yet answers "coming soon" and opens no prompt.
    - `WallpaperService.processReceipt` routes: a wallpaper, then a pack, else unknown as before.
    - `Template.IconPacks`, the version 5 rehearsal's expected line, StudioReceipt's `pack=<id>`.
    - Nothing on the phone shows packs yet: that's P12.2 step 4 (Phone Studio). The five developer
      products come after the review; their ids go in `Config/IconPacks`'s `PRODUCTS`.
    - **Reconcile:** safe on version 6 saves. It adds the missing table and touches nothing else, so
      no DataVersion change is needed. New test saves and Studio's copy of the live save get it the
      same way, and a version 94 server leaves it alone.
      - Studio only: add "IconPacks" to the expected lines of the version 5 rehearsal log
        (`V5Start.differences`), as DataVersion and UnleveledXP are.
    - **Must-fix, receipts:** WallpaperService's `ProcessReceipt` stays the game's only one.
      - It routes by product: a wallpaper first, then a pack, else the unknown-product answer as
        now.
      - Each grant runs in its own `PlayerDataService.update`, and checks its own table's
        `Receipts` before answering PurchaseGranted.
    - **The pack grant follows WallpaperSave.grant's rules:**
      - once per purchase id;
      - `Receipts` capped at 100, oldest first out;
      - an already-owned pack keeps its first entry, and the receipt is still recorded;
      - broken fields are repaired;
      - Free packs are never stored;
      - `Current` falls back to Standard when unknown or not owned.
      - Best done by letting WallpaperSave take the table's name, not by copying it.
    - **Cash packs:** the checks, the payment, ownership and the Bank entry happen in one update, as
      WallpaperService.buy does.
    - **The phone reads packs the way it reads wallpapers:** a Get request and an update event,
      never Player attributes.
    - **QA:** StudioReceipt needs a `pack=<id>` word. G2d's "not a wallpaper" product must be
      neither a wallpaper nor a pack.
    - **Tests to add:**
      - the Template default;
      - Reconcile on a version 6 save without the table;
      - a fresh test save has it;
      - broken values are repaired;
      - receipt routing, and no product id that's both a wallpaper and a pack;
      - the cap.

## When it's built

- **With P12.2 step 4 (Phone Studio in Shopping),** because that's where packs are sold.
- It needs step 2 first: the new home screen draws image icons. Step 2 draws every icon through one
  lookup, so a pack plugs in without redoing the home screen.
- **Size:** about 1–1.5 sessions, plus Gameplay's review of the saved data.
  - Each pack after that needs only its art, its checks and its product.
