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
- **The other signs:** QA's first look only took signs whose supports are named "Post". It missed
  two other T&L signs, which are still T&L's to fix (section 3):
  - the academy's AccessibleStall sign (support named "SignPost");
  - Junction's bay B sign.

## 2a. World's sign supports (World's 12r; main 2773eed): PASS

Verified in Studio by measurement on 2026-12-20, read only in Edit with nothing changed, plus World's
pictures in `captures/signs/`.
- **The modules:** Studio's Sawyer, CopperSpoon, CommercePark and Commons match the save note in
  bytes and Adler-32. Main's files match it in bytes and sha1.
- **Nothing crosses a face.** Every lettered face of the fixed signs was tested for any visible part
  within 0.5 in front of it:
  - **The Copper Spoon's driver sign:** the panel is 0.36 thick and the posts sit inside it, 0.10
    under its top.
  - **The accessible-parking signs:** Commerce Park's 5 and Lakeside's copy are each 0.30 thick, and
    the post sits inside, 0.10 under the top.
  - **Sawyer's pylon:**
    - the posts sit inside the panel and the top, and end 0.10 under the top;
    - "SAWYER" and "LUMBER & BUILDING SUPPLY" are clear on both faces.
  - **Sawyer's timber shed:**
    - "SAWYER TIMBER YARD" and the drive-through line now stand in front of the shed posts and the
      rack uprights;
    - the posts are behind, and the post shoes are below.
  - **Sawyer's two parking signs:** each post stands behind the lettered front, flush with its top.
    That's as built, and World didn't need to change them.
- **The arch reads "START · FINISH" in full:**
  - the banner ends at the posts' inner faces (z ±4.90), and nothing covers it;
  - the lettering fits on both faces, at 389 and 390 of the label's 392 pixels;
  - World's after picture shows the S and the H whole;
  - it fills the banner almost to the posts. So seen at a sharp angle, a post can still hide the
    edge of the first or last letter. Straight on, it reads in full.
- **Wording and colours** are as before on every face: the diff changes no text or colour.
- **Placement:** the signs stand where they were, with two intended changes:
  - the two shed signs moved about 1 stud forward, onto the posts' faces;
  - the banner is 0.3 shorter at each end.
- **Trees:** some accessible-parking signs have a tree's leaves near the face (StoreMaple). That's
  planting, not a support, and the after picture shows the sign clear.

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

## 2b. Residential's owner-only test entry (12t; main 9bcb2e5): the Edit part PASSES, the Play part waits

The pass lines are in RESIDENTIAL_MOBILE_AND_ACCESSIBILITY_TESTS.md, section 5. Done on 2026-12-20,
read only in Edit with nothing changed:
- **The files:** Studio = main, in bytes and sum, for both the controller (9388, sha1 0de9449d…,
  unchanged from the draft QA read) and init.client.luau (1495, sha1 031f585d…). The only change to
  init.client.luau is the one "HomeTestEntry" line, marked TEMPORARY. No test prompt or part is left
  in Workspace.
- **The gate, verified in Studio** (pass line 2): a copy of the module, never put in the place, was
  called with the place's own values. Only true or false was printed.
  - True for the owner in this place.
  - False for another user id, Studio's test players -1 and -2, user 0, place 0, another place id,
    a group-owned place, and creator 0.
  - So a Studio two-player test gives neither player a prompt.
- **By reading the code** (pass lines 2 to 4):
  - Start returns at once unless the gate is true, so a non-owner gets no prompt at all.
  - The code has no remote, no saved data, no attribute and no chat or DEV hook. Only the owner's
    own screen changes.
  - The owner check is `userId == game.CreatorId`, for a user-owned place only, with no fallback. No
    user id or name is written in it.
- **Pass line 5, easy to remove: PASS.** It's one file and one line, both marked TEMPORARY.
  - The roadmap's pre-launch entry (line 2144) names both paths (Residential, main 7053c02):
    `src/client/Controllers/HomeTestEntry.luau`, and its `"HomeTestEntry",` line in
    init.client.luau's CONTROLLER_ORDER.
  - A search of src finds nothing else that uses it.
- **Residential's own Play,** reported and not repeated here:
  - the four prompts show;
  - each shut door stops the character, open it walks through, closed it stops again;
  - the doors swing like DoorService's at 95°;
  - the back door's Trim and Threshold stay solid;
  - the entrance clears.
  - Residential's pictures 05–07 in `captures/residential-12t/` show both of townhome 1's doors and
    the entrance open.
- **Still to do in QA's Play turn** (queued after T&L on the Studio line):
  - pass line 1 on the iPhone 7 and the iPhone 17 Pro: tap each prompt, Open and Close, and walk
    the part B routes;
  - the other homes' doors, the balcony doors and the bike room still block;
  - pass line 3 on the server: every door piece still collides and stands where it did during the
    owner's walk;
  - no new console errors.

## 3. Still to come before the save

- **QA's Play turn:** sections 2 and 2b.
- **T&L's next turn:** the academy's AccessibleStall sign, and Junction's bay B sign.
  - The AccessibleStall sign is 0.12 thick, and its 0.24 SignPost crosses both lettered faces.
  - Both are checked the same way as section 2a.
