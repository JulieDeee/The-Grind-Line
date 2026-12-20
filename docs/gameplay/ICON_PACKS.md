# Icon packs: what to make, and how they work in the game

Julie's decision (2026-12-19, late): icon packs are sold in the phone, and she makes their art.
Department 12 (UI/UX & Phone) builds the shop and the switch. This page says what a pack is and
which files to make.

## The 13 packs and their prices (Julie, 2026-12-20)

Her prices replace the first "20 Robux" for every pack. All 13 are available from Level 1, since
Shopping opens there.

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
| Champagne Society | 15 Robux |
| Royal Prestige | 20 Robux |

- **Free** packs are owned by everyone. **Game cash** packs are bought in the shop the way Cash
  wallpapers are. **Robux** packs each get a developer product at the price above, made once the art
  has passed the checks.
- Robux purchases wait for Julie's purchase-test decision (approval request E).

## What a pack is

- A full set of the phone's **11 app icons** in one style.
- It changes the look of the icons only: every app, its unlock level and its badges stay the same.
- **Free, or bought once and kept for good,** like a wallpaper.

## Where it's sold

- **Shopping › Phone Studio**, in an **Icon packs** section beside Wallpapers.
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
  - **Gameplay reviewed it (2026-12-20): safe, with one must-fix and some conditions.** It goes to
    Julie as one small decision (a new save field). Nothing is built before her answer.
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
