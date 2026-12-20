# Icon packs: what to make, and how they work in the game

Julie's decision (2026-12-19, late): icon packs are for sale at **20 Robux** each, and she makes and
uploads their art. Department 12 (UI/UX & Phone) builds the shop and the switch. This page says what
a pack is and exactly which files to make.

## What a pack is

- A full set of the phone's **11 app icons** in one style.
- It changes the look of the icons only: every app, its unlock level and its badges stay the same.
- **Bought once, kept for good**, like a Robux wallpaper.

## Where it's sold

- **Shopping › Phone Studio**, in an **Icon packs** section beside Wallpapers.
- Each pack shows its name, a preview of its icons, and its price as **20** with the Robux icon.
- Buying goes through Roblox's own purchase window (one developer product per pack).
  - Purchases wait for Julie's purchase-test decision (approval request E). Until then, nobody taps
    Buy.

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
- **Then the pack's developer product is made at 20 Robux,** in the place switch to The Grind Line
  (Executive Development gives the window).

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

## When it's built

- **With P12.2 step 4 (Phone Studio in Shopping),** because that's where packs are sold.
- It needs step 2 first: the new home screen draws image icons. Step 2 draws every icon through one
  lookup, so a pack plugs in without redoing the home screen.
- **Size:** about 1–1.5 sessions, plus Gameplay's review of the saved data.
  - Each pack after that needs only its art, its checks and its product.
