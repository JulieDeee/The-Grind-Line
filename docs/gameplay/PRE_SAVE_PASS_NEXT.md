# QA's pass before the next coordinated save

What's in Studio unsaved, and QA's check of each before Executive Development saves. Each line is
marked:
- **verified in Studio:** measured or played in Studio;
- **by reading the code;**
- **Julie's check on Grind Line Test:** what Studio can't show, because every Studio Play is a new
  in-memory save.

Julie hears only failures and real blockers.

## 1. T&L's sign posts (Julie's section 5; main fa7769d): PASS

Verified in Studio by measurement on 2026-12-20, read only in Edit with nothing changed.
- **The modules:** Studio's five builders match T&L's table in bytes and sums, and main's files
  match it in bytes and sha1.
- **The posts:** on all 8 signs, each post is inside its panel's thickness or behind it, and stops
  0.10 under the top. So the posts show only below.
- **The wording:** both faces read as built.
- **Colours and place:** the diff changes only thickness and post heights.
- **Julie's two examples:** both are among the 8.
- **The other signs:** all 13 Westbridge signs with posts pass.

World's own three signs come in 12r.

## 2. The Icon packs section (UI/UX & Phone's 12q; main 5630404)

**Already checked (2026-12-20):**
- **The modules, verified in Studio, read only:**
  - Studio's PackView, IconPackApp, ShopApps, PhoneController and Config/IconPacks match the save
    note in bytes and FNV-1a;
  - main's files match it in bytes and sha1.
- **The 24 packs at Julie's prices, by reading the code.** Config/IconPacks lists 6 free, 9 for cash
  and 9 for Robux. That matches her two lists (LEVEL_11_PLAYTEST_RESPONSE_2026-12-19.md and roadmap
  line 715):
  - **Free:** Standard, Sugar Pop, Retro Remix, Wild Terrain, Comic Rush, Matcha Mood.
  - **Cash:** Coastal Escape $300, Botanical Bliss $300, Sunset Boulevard $300, Street Edition $400,
    Arctic Frost $400, Pixel Overdrive $500, Heavy Duty $500, Blueprint $500, Turbo X $750.
  - **Robux:** Neon Nights, Cosmic Dreams, Midnight Carbon, Holo Wave and Moonlight Club at 10; Rose
    Gold Society and Heritage Club at 15; Royal Prestige and Emerald Empire at 20.
- **The Robux gate is unchanged:**
  - by reading the code: `ROBUX_ON_SALE` is still false;
  - by reading the code: 12q didn't touch IconPackService (last changed in ca5c1e9). Its Buy on a
    Robux pack answers "This icon pack is coming soon" with no purchase window, while
    `ROBUX_ON_SALE` is false or the pack has no product;
  - by reading the code: no developer product is listed (Julie's "Not yet");
  - by reading the code: the client never calls MarketplaceService. A Robux pack's page button is
    "Coming soon", with no action;
  - verified in Studio, read only: Studio's config and service hold the same lines.
- **Locked apps stay locked,** by reading the code: PhoneController puts a pack's picture only on
  unlocked apps.
- **Shopping at Level 2,** by reading the code: Config/Apps unlocks Shopping at 2. Julie: "Level 2
  is fine".

**In QA's Play** (iPhone 7 and iPhone 17 Pro emulators, on a realistic save):
- **The save:** a Level 11 save with cash, an owned bike and the phone. Not a blank profile.
- **Before Level 2:** at Level 1, Shopping is locked and the packs can't be reached. Standard is the
  phone's own look.
- **The list:** Shopping, then Phone Studio.
  - The summary, then Free 6, cash 9 and Robux 9, in Julie's order.
  - Every price as listed above. Robux prices with the Robux icon, never "R$".
  - Every row, title and price fits both phones.
- **Robux packs:** each page shows its price with the Robux icon and "Coming soon".
  - Tapping it does nothing, and no Roblox purchase window opens.
  - A Buy sent straight to the server for a Robux pack answers "coming soon", and still no window
    opens.
- **A cash buy:**
  - **The pack:** one 12q didn't buy, for example Arctic Frost at $400.
  - **The payment:** cash drops by exactly its price.
  - **The Wallet:** it shows "Icon Pack Purchase: Arctic Frost" for −$400.
  - **The pack's page and list:** the page says "You own this", and the list tags it Owned.
  - **Buying it again:** refused ("You already own this icon pack").
  - **With too little cash:** Turbo X says "Need $… more", and the cash doesn't change.
- **Use:**
  - a free pack, then a bought one, change the home screen, the dock and the open app's header;
  - at a level with apps still locked (Level 2), those keep their lock and dim look under every
    pack;
  - Standard brings back the built-in icons;
  - "In use" follows the pack on the phone.
- **The console:** no errors or warnings from the phone modules.

**Julie's check on Grind Line Test:** a bought pack and the pack in use are still hers after a
rejoin.

## 3. Still to come before the save

- **Residential's 12t:** the owner-only test entry. The pass lines are in
  RESIDENTIAL_MOBILE_AND_ACCESSIBILITY_TESTS.md, section 5.
- **World's 12r:** its three signs and its full sign list, checked the same way as section 1.
