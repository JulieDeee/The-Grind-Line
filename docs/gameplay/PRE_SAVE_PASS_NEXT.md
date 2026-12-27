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
  two other T&L signs, which T&L has since fixed (section 1a):
  - the academy's AccessibleStall sign (support named "SignPost");
  - Junction's bay B sign.

## 1a. T&L's two other signs (main dbe168d): PASS

Verified in Studio by measurement on 2026-12-21, read only in Edit with nothing changed. Studio's
Academy and Junction match main in bytes, sum and sha1.
- **The academy's AccessibleStall sign:**
  - it's now 0.30 thick (2.00 × 1.80);
  - the SignPost sits inside the panel (±0.12 within ±0.15) and stops 0.10 under its top;
  - nothing stands in front of either lettered face.
- **Junction's stand B sign:** nothing stands in front of its face. The rods are above it.
- **The COURIERS fascia:**
  - the office front's red band and mullion touch it only within 0.15 of its west end;
  - the lettering takes 188 of the label's 378 pixels, centred, so they stay clear of it.
- **Seen, not checked:** one courier canopy fixture stands within 0.5 in front of stand A's sign's
  back face. Stand A wasn't changed.

## 1b. T&L's driving call strip (Julie's section 7; main 0e6e775): PASS

Verified in Studio on 2026-12-21, in QA's Play. DrivingRole was set to "Driver" on the client, and
the jobs were rung with the dev panel's RingJob.
- **A long job takes two lines and fits on both phones.**
  - The longest job title was used (30 characters): "$280 · Warehouse Sweep: Racked Aisles".
  - The caller line moves up. Nothing is cut, and the buttons cover nothing.
  - The strip is 306 wide on the iPhone 7 and 345 on the iPhone 17 Pro.
- **A short job stays on one line** at full size: "$100 · Car Wash".
- **The phone stays down** for the call while driving.
- **Tapping Decline** closes the strip.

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

## 2. The Icon packs section (UI/UX & Phone's 12q; main 5630404): PASS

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

**In QA's Play, 2026-12-21: PASS.** Verified in Studio on the iPhone 7 emulator, and the list also
on the iPhone 17 Pro. Play only, nothing saved.
- **The save:** Studio's own new save (API access is off), with an R15 avatar. It was raised through
  the dev actions to Level 11 with $1,000 and the Cruiser bike.
- **Before Level 2:** at Level 1, Shopping shows its lock and "Lv 2".
- **The list:** Shopping, then Phone Studio.
  - First the Wallpapers row and the summary: "In use: Standard. You can use 6 of 24…".
  - Then Free 6, cash 9 and Robux 9, in Julie's order at her prices.
  - Robux prices show the Robux icon, with "Robux packs are coming soon.". No "R$" anywhere.
  - On both phones, all 77 texts fit, and none is wider than its box.
- **Robux packs:**
  - Neon Nights' page shows "10 through Roblox · coming soon" and its 11 icons.
  - Tapping "Coming soon" does nothing: no purchase window opens, and the cash doesn't change.
  - A Buy sent straight to the server for Neon Nights or Emerald Empire answers "This icon pack is
    coming soon". No purchase window opens.
- **A cash buy (Arctic Frost, through the phone):**
  - the cash goes from $1,000 to $600;
  - the page says "You own this", and its button becomes "Use this icon pack";
  - all 11 pictures load, and the list tags it Owned;
  - the Wallet shows "Arctic Frost −$400, Icon Pack Purchase".
  - **Buying it again:** "You already own this icon pack", and the cash stays $600.
  - **With too little cash:** Turbo X's "Buy for $750" shows "Need $150 more", and the cash stays
    $600.
- **Use:**
  - **Sugar Pop, through the phone:** it shows "In use" and changes the header, the home screen and
    the dock. Wallpapers keeps its own icon.
  - **Arctic Frost at Level 2:** the 7 open apps and the 4 dock icons show exactly its pictures.
    Community, Messages, Garage and Skills keep their lock and level, with no pack picture.
  - **Standard:** no pack picture is left. The list shows Standard "In use", Sugar Pop Free, Arctic
    Frost Owned and Turbo X $750, and says "You can use 7 of 24".
- **The console:** no errors from the phone modules. The only errors came from QA's own probes, and
  from an asset id that fails in every Play.

**Julie's check on Grind Line Test:** a bought pack and the pack in use are still hers after a
rejoin.

## 2b. Residential's owner-only test entry (12t; main 9bcb2e5): PASS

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
- **QA's Play, 2026-12-21: PASS** on the iPhone 7 and the iPhone 17 Pro. Verified in Studio, on
  Studio's new save with an R15 avatar. Play only, nothing saved.
  - **Pass line 1:** the four "Test entry" prompts show. Each opens and closes with a tap on both
    phones.
    - **Townhome 1's front door:**
      - shut, it stops the character;
      - open, the slab swings 1.89 inward, and the character walks about 4.2 in;
      - closed, it's back exactly where it was and stops the character again.
    - **Townhome 1's back door:**
      - open, the glass, leaf and handle swing into the kitchen;
      - the Trim and Threshold stay solid, and the character still walks out about 4 onto the
        terrace;
      - closed, every piece is back, and it stops the character from the terrace.
    - **Block A's entrance:**
      - open, the glass, frame and both handles clear;
      - the character walks 3.1 in, at the middle and 3.5 to either side;
      - closed, it's back exactly and stops the character from the lobby.
    - **Apartment A2's door:**
      - open, the character walks about 4 in;
      - closed, it's back exactly and stops the character from inside.
  - **Pass line 3, on the server:** while the doors were open, the server's 711 door pieces and all
    4,458 Residential parts kept their place and collision, with the same fingerprint as before.
    The server has no test entry prompt and no attribute about it.
  - **The other homes' doors, the balcony doors and the bike room:** with the four doors closed,
    the client matches the server exactly:
    - on every door piece;
    - on all 4,319 Residential parts outside the grounds. The grounds' trees sway on the client
      only.
  - **The console:** no errors from HomeTestEntry.
  - **Seen along the way, not failures:**
    - an incoming call raises the phone over the prompt, and closing the phone uncovers it;
    - a prompt low on the left sits under Roblox's touch thumbstick area. QA turned the camera to
      bring it to the middle, as a player would. A tap there wasn't tried.

## 2c. UI/UX & Phone's HudController sync (12q3; main ed32c4c): PASS

- **Verified in Studio, read only in Edit on 2026-12-21:** StarterPlayerScripts.Client.Controllers.
  HudController matches main ed32c4c. Both are 42,432 bytes with Adler-32 952027764, and main's
  sha1 is 27dd2a3a…. The disk copy matches main too.
- **The Play:** 12q's Play on both phones covers it (UI/UX & Phone, all 120 pairs). Executive
  Development asked for no second Play, and QA saw no reason for one.

## 3. Still to come before the save

Nothing from QA: 1, 1a, 1b, 2, 2a, 2b and 2c were saved in version 107, section 4 (12u + 12v) in version 108, section 5 (12x + 12y) in version 109, and section 6 (12z + 12z2 + 12aa) in version 111, and section 7 (12ab) in version 113, both published to Grind Line Test. Section 8 (12ab2 + 12q4) and section 9 (12ad, with 12ae and 12ac) are in version 116, published to Grind Line Test. Sections 10 (the "Neighbors" rename) and 11 (Residential's re-planned homes) are in version 118. Section 12 (Gameplay's Wave A checkpoint 2 and World's 12ag) is in version 119.

**After the save:** Julie's check on Grind Line Test (section 2). A bought pack and the pack in use
should still be hers after a rejoin.

## 4. After version 107: Gameplay's 12u + 12v (main 476da3a): PASS
- **Verified in Studio (QA's pre-save Play, 2026-12-21):**
  - the trail to the next car;
  - the job panel's pay and title on the iPhone 7 and the iPhone 17 Pro;
  - Finish at 85% with no car skipped;
  - Level 11's 2 cars;
  - the window groups taking turns;
  - the litter cells at each site, counted against World's table.

  Before and after: Studio = main 476da3a in all 188 scripts, and nothing saved. Details are in docs/gameplay/call-sim/SECTION9_AUDIT_2026-12-20.md, section 13.
- **By reading the code, and Gameplay's own Plays:** section 12.
- **Not holding the save:**
  - Mr. Ellis rings only after World moves the Auto Service yard cars;
  - the Fleet Detail is about twice the work for the same pay (for Gameplay);
  - Animal Care's focus share: accepted by Executive Development (roadmap f56903a), as a variety note in Julie's playtest response.
- **Julie's check on Grind Line Test:** the Level 11 and 12 playtest, for how it feels over a long session.

## 5. After version 108: Gameplay's 12x (main 97e1a35) and Executive Development's 12y (main d310a98)
- **12x, the Fleet Detail (no vehicle more than an SUV's 20 spots a step):**
  - the code side passes (QA);
  - Gameplay's Play passes every line of QA's section 14;
  - **verified in Studio, read only:** Studio = main 97e1a35 in all 188 src scripts.

  Details are in docs/gameplay/call-sim/SECTION9_AUDIT_2026-12-20.md, sections 14 and 16.
- **12y, Westbridge Auto Service's yard cars 2 further from the fence:**
  - QA's read-only pre-check: after the move all 3 yard cars have room, so Mr. Ellis's Service Detail can ring (section 15);
  - not in Studio yet: Executive Development's turn.
- **Verified in Studio (QA's combined Play of 12x + 12y, 2026-12-21): PASS, all 7 of section 15's lines.** Mr. Ellis's Service Detail rings with 2 yard cars at Level 11 ($145, 120 XP) and all 3 at Level 12 ($190, 150 XP); every spot is reachable; the guide leads between cars; Finish at 85% can't skip a car; the Fleet Detail has 59 spots a step (19 / 20 / 20) at $190. Before and after: Studio = main e98e2a5, nothing saved. Details in section 17.

## 6. After version 109: Residential's 12z (main 1ecde8e) and World's 12aa (main 6e95624): PASS

### 12z, the owner-only test entry on a live server, and a fifth door
**Why:** on version 109 Julie couldn't get in. The gate was checked once, at the client's start, and a live client can start before the game knows its creator.

**By reading the code:**
- Start now waits for the game to load, then asks again every 2 s, for up to 60 s, while the place or the creator still reads 0.
- The rule is unchanged: Grind Line Test, a user-owned game, its creator only, no fallback.
- The client starts each controller in its own thread (`task.spawn` in init.client.luau), so the wait holds up no other controller. Off Grind Line Test it returns as soon as the game knows its place.
- The new log line prints only on Grind Line Test, and only true or false. No id or name is in it.
- The fifth door (Willow Crescent 1's front door) uses the front doors' code.
- It stays on the pre-launch removal list.

**The retry, run from the module's own code** (QA's Lune check, its `allowed` and `resolve` taken from the file as they stand, with stand-in ids). 10 of 10 as designed:
- **True:**
  - the creator known at once (1 read, no wait);
  - the creator unknown for 3 reads, or for 30 reads, which is 60 s;
  - the place unknown for 5 reads.
- **False:**
  - the creator unknown for 31 reads, or never known: it stops at 60 s;
  - another user, even once the creator is known;
  - another place, a group-owned game or a negative id, at once, with no wait.

**Tests:** 397 of 397 at 1ecde8e. selene finds nothing in HomeTestEntry.

**Verified in Studio (QA's Play, 2026-12-21; Play only, nothing saved):**
- **Before and after:** Studio = main 1ecde8e in all 188 src scripts (QA's digest 188 / 12335 / 1019744111). HomeTestEntry is 11,533 bytes, sha1 3dab05b1….
- **The log line** read "on (user-owned game true, creator known true, you are the creator true)". There were no errors from HomeTestEntry.
- **The five prompts show:** townhome 1's front and back doors, block A's entrance, flat A2's door and Willow Crescent 1's door. Each reads "Open", with no hold and an 8-stud reach.
- **Willow Crescent 1's front door:**
  - Shut, it stops the character 1.34 short from the porch and 0.88 short from the hall.
  - Open, the slab swings into the hall, and the character walks 4.4 into the hall and 6.6 to 6.8 out onto the porch.
  - Closed from either side, it's back exactly where the server has it, and solid.
- **All five doors, opened and closed:**
  - Each opens with "Close" showing, and only its moving pieces become passable: the slab, the back door's leaf, glass and handle, or the entrance's glass, frame and 2 handles.
  - Closed, every piece is back 0.0000 off, with its collision and transparency restored.
  - After, the client's 88 door pieces match the server's exactly.
- **On the server, the whole time:** all 4,458 Residential parts kept their place, collision and transparency (the same fingerprint before and after). There was no test-entry prompt or attachment.

**Not checkable in Studio:** a live client's late creator. In Studio the creator is known at once. The retry is checked through `resolve` (above). Julie's live check covers the rest: if the entry is still off, her /console line says which part of the gate said no.

### 12aa, Westbridge's lawns are Maplewood's grass
**Why:** Julie asked why Westbridge's grass differs from Maplewood's.

**By reading the code:**
- The only change is `L.lawn` in tools/westbridge-build/WB.luau. It's now plain Grass, no variant, 527a36.
- No game code reads a part's MaterialVariant or the lawn colour. GL_Lawn is only in the kit's Build and Lot, which are unchanged.
- So no job, no GrassService zone and no mowing work depends on it. The material was Grass before, and still is.

**Verified in Studio (read only in Edit):**
- WestbridgeKit.WB = main 6e95624 (22,573 bytes, Adler-32 1007421277).
- No part with GL_Lawn is left anywhere in Workspace, and no part is the greybox's bright 78aa5a.
- Under Westbridge, 125 Grass parts are 527a36 with no variant: World's 125 lawn parts. The 3 greybox lawns are 527a36 too.
- That's the same as Maplewood's 8 lawn parts (527a36, no variant).
- **Only lawns were recoloured:** the 128 parts at 527a36 under Westbridge and its greybox (56 Parts, 72 WedgeParts, all Grass, no variant) are all lawns: Lawn 71, Corner 26, CommerceCorner 24, and one each of Verge, IslandLawn, TownHallLawn, EventLawn and the 3 greybox lawns. No tree, bed, boxwood or lamp piece is among them.
- Westbridge's ground is still 608a42, and the GL_Lawn MaterialVariant is still in MaterialService.
- **The look:** World's before-and-after pictures are in `captures/grass-12aa/`. It's Julie's to judge on Grind Line Test.

**Julie's check on Grind Line Test, after the save and publish:**
- the test entry at all five doors on her phone, with her /console line if it's still off;
- Westbridge's lawns against Maplewood's.

### 12z2, the test entry also for a listed tester (main 6cee86d): PASS
**Why:** Julie's phone signs in to an approved tester's account, not the game's owner. So 12z's owner-only gate rightly refused her (Executive Development's finding, booleans only).

**By reading the code:**
- **The gate:** on Grind Line Test only, the owner (unchanged) or a listed tester. Anywhere else it stops at once, the live game included.
- **What counts as a tester:** TesterController's "TesterSaves" panel being there.
  - TesterController builds that panel only when the server's TesterSaveUpdate arrives.
  - TesterSaveService sends it only to testers: everyone in Studio, the listed accounts on Grind Line Test, and nobody on the live game.
  - Nothing else in src makes a "TesterSaves" GUI.
- **Nothing new on the server:** no remote and no server change. TesterController and TesterSaveService are unchanged.
- **The panel's name is the one dependency.** Both files come out together before launch (roadmap 442ce88).
- **On a client someone has modified:** a made-up panel would open the doors on that player's own screen only. That's what client-side noclip already does, so nothing new is exposed.
- **Grind Line Test only:** after the first minute, Start keeps checking every 2 s, so a late tester's answer still turns it on. It prints the line again when it does.
- **One change from 12t:** in Studio every player counts as a tester, so every player gets the prompts there, a two-player test included. That's accepted with Executive Development's decision.

**The gate, run from its own code** (QA's Lune check, stand-in ids). 14 of 14 as designed:
- **On:**
  - the owner known at once, or after 3 reads of 0;
  - a non-owner tester whose answer comes after 4 or 30 reads;
  - a tester in a group-owned game;
  - the place unknown for 5 reads, then a tester.
- **Off:**
  - neither owner nor tester (after 60 s);
  - a tester in another place, or the owner in another place such as the live game, at once;
  - a tester with place 0 throughout;
  - a tester answer that isn't a boolean;
  - a group-owned game whose "creator" id matches;
  - creator and user 0.
- A tester whose answer comes after 31 reads is off when `resolve` returns. Start's own loop turns it on later (by reading the code).

**Tests:** 397 of 397 at 6cee86d. selene finds nothing in HomeTestEntry.

**Verified in Studio (QA's Play, 2026-12-21; Play only, nothing saved):**
- **Before and after:** Studio = main 6cee86d in all 188 src scripts (QA's digest 188 / 12335 / 688066413). HomeTestEntry is 13,746 bytes, sha1 4db39dc4….
- **The log line** read "on (user-owned game true, creator known true, you are the creator true, tester false)". The owner check turned it on before the tester panel came. There were no errors.
- **The tester signal:**
  - the server counts the Studio player a tester, and the panel was built;
  - a fresh copy of the module sees it (`tester()` true);
  - `allowed` is true for a stand-in non-owner with the real panel check, and false for the same player without it;
  - it's true for the owner without it, and false for a tester in another place.
- **All five doors:** open with "Close", and close back 0.0000 off, with collision and transparency restored.
- **On the server:** all 4,458 Residential parts were unchanged (the same fingerprint before and after), with no prompt or attachment.

**What only Julie's next live visit can show:** her button appearing on her tester account.
- In Studio everyone counts as a tester, and the Studio account is the owner.
- On Grind Line Test her /console line should read "… you are the creator false, tester true" with the entry "on".
- If it reads "tester false", her save never sent the tester update.

**From QA, 12z, 12z2 and 12aa can go in the next save.**

**Julie's check on Grind Line Test, version 111 (2026-12-21):**
- the phone check, parts A and B (RESIDENTIAL_MOBILE_AND_ACCESSIBILITY_TESTS.md section 4);
- the icon pack and her save across a rejoin;
- Westbridge's lawns against Maplewood's.

**Part B, on her tester account:** her /console line should read "[HomeTestEntry] on (… you are the creator false, tester true)", with five "Test entry" prompts. Her readings come to QA.
- **Confirmed live (Executive Development, 2026-12-21):** Julie got inside the homes on version 111 on her tester account, so the tester path works live. Her part A, B and C readings haven't come in. Her visit's new issues (the homes dark inside, the detached house's stairs blocking its front door) go to Residential as 12ac.

## 7. Gameplay's 12ab, the whole Town Hall lawn (main 02db7ef): PASS

**Why:** Julie's mowing picture showed the Town Hall lawn mowed in strips, with bare lanes along its trees. The job had three areas with 6-stud gaps along the two lines of trees.

**The change, by reading the code:**
- `Config/WorkSites` TownHallLawn is now one area: x −97.5..−38, z −506..−457, y 0.12. That is exactly the TownHallLawn part (Studio: x −97.5..−38.0, z −506.0..−457.0, top 0.12, Grass).
- Grass spots stay off the trees through JobService's head-height check, as on every lawn. Nothing else changed in src.
- **Pay:** Jobs.TownHallLawn is still $440 and 275 XP. The reward pays the job's own pay and XP plus the quality tip, as every job does.
- **Tests:** 397 of 397 at 02db7ef. The new checks (one area, and $440 / 275 XP) are inside the Levels 11–12 test. selene finds nothing in WorkSites.

**Verified in Studio (QA's Play, 2026-12-21; Play only, nothing saved):**
- **Before and after:** Studio = main 02db7ef in all 188 src scripts (QA's digest 188 / 12335 / 2402094953). WorkSites is 5,327 bytes, sha1 306dca12….
- **The job:** Mrs. Bennett's call rang and was accepted. The mower was handed over at the lawn.
- **The grass (pass lines 1 and 2):**
  - 740 spots, all on the lawn (x −96.5..−39.0, z −505..−458, all at y 0.12). None is inside a trunk.
  - 71 spots in each of the two old bare lanes (x −79..−73 and −57..−51).
  - The grass comes right up to the trunks, at the grid's 2-stud cells. The nearest spot centres are 2.71 from the oak at (−76, −490) and 2.38 from the blossom at (−54, −470), with 9 and 10 spots within 3 studs of their bark. The two boulevard trees at x −37 on the lawn's east edge are the same (2.29 and 2.00).
  - **Reach:** all 740 spots have a standable place (the game's 1.6 × 4.4 × 1.6 box, clear on the lawn) within the mower's 4.7 reach.
- **A steady player's walk** (16 north–south passes 3.72 apart, round the two Town Hall trees, game time):
  - no waypoint got stuck, at a tree or at the sidewalk's curb;
  - 85% (629 of 740) at 49.2 s; the 16 passes took 56.4 s and cleared 724.
  - The 16 left were at the lawn's two ends where the passes turn, and one between passes. None is by a trunk.
- **The finish (pass line 3):**
  - Move on sent at 578 of 740 (78%) was refused.
  - Move on at 724 of 740 was accepted: 740 of 740, then the reward.
- **The pay (pass line 4):** $440 and 275 XP, plus the quality tip ($44 at 97%, Excellent).
- **Console:** no JobService warning or script error.
  - A Studio message, "TexturePack property set failed to upload … PermissionDenied", appeared several times. It's Studio's own upload service, not a game script. No MaterialVariant in MaterialService has a TexturePack set, and it doesn't come from 12ab, which only changes a config table. It wasn't in the 12z2 Play.
- **After (pass line 5):** Studio = main again, in Edit, with nothing of QA's left.

**Maplewood Park's dark grass:** Gameplay found the cause and made no change, so there's nothing to check.

**From QA, 12ab can go in the next save.**

**In version 113, published to Grind Line Test (2026-12-21):** what Julie's mowing should show is the whole Town Hall lawn in grass, including the lanes along both trees, with the job finishing as before at $440 and 275 XP.

## 8. Gameplay's 12ab2 (shaded grass under trees) and UI/UX's 12q4 (wallpapers in Phone Studio, faster icon packs): both PASS

**Studio = main 9f1a4da** (12ab2 is main 15f7b51, under it) in all 188 src scripts, before and after QA's Play (QA's digest 188 / 12336 / 217780126). Nothing was saved, and nothing of QA's is left. The tests pass, 398 of 398. selene finds nothing in the 10 changed modules.

### 12ab2: the tall grass under a tree looks like grass in the shade (main 15f7b51)
**Why:** under Maplewood Park's big maple the uncut tufts looked almost black. Julie approved the shaded look from Gameplay's pictures.

**By reading the code:**
- The server tags every TrunkCollider "TreeTrunk" at start, when it lists the hidden solids after the props are ready.
- Each mowing job's client finds the trees within 24 studs of its spots once. A spot inside 85% of a tree's box, under a top more than 4 studs above it, gets GrassTuftShade; every other spot gets the plain tuft. If the shaded mesh is missing, the plain one is used.
- GrassTuftShade is the same tuft mesh with a look saved in the place: ServerStorage.PropLooks.GrassTuftShade and its PropLooksBackup copy. Each is a SurfaceAppearance using the tuft's own picture, with the same picture as its emissive mask, tint 150, 200, 110, strength 1.
- Pay, XP, spots, Lighting and the trees are unchanged.

**Verified in Studio (Mrs. Foster's Grounds Mowing at Maplewood Park, Level 7):**
- 433 trunks tagged on the server, the same as the place's 433 TrunkColliders. The tags are added at runtime only; Edit has none.
- **The tufts:** 652 spots (the same as Gameplay's count). 651 tufts were drawn, since 1 spot was cut as QA arrived: 457 plain and 194 shaded, each shaded tuft with its SurfaceAppearance.
- **Where they are:**
  - All 194 shaded tufts are inside a tree's 85% oval, and no plain tuft is.
  - Within 10 studs of the big maple (−121, −45) there are 55 tufts, all shaded.
  - In QA's picture from beside the maple, the tufts under it read as green grass in the shade, not near black.
- **Cancel:** all 651 tufts were gone within about 2 s.
- **The console:** no "[PropService] no saved look GrassTuftShade" warning, and no script error.

### 12q4: the wallpapers move into Shopping › Phone Studio at Level 2; icon packs load sooner (main 9f1a4da)
**Why:** Julie: "start wallpaper at level 2 so we can get rid of the app and move it all over to shopping".

**By reading the code:**
- Wallpapers moves from Apps.LIST to Apps.HOSTED (host Shopping, Level 2). Its id, saves, purchases and receipts stay.
- openApp sends the id to Phone Studio's Wallpapers tab.
- UnlockService reads Apps.LIST, so no Wallpapers badge or card line is made.
- WallpaperService has no level gate, so a wallpaper bought or in use before Level 2 stays.
- Icon pack pictures are one 150 px size everywhere. A background preload, once a session and 8 s after the packs arrive, fetches them 6 at a time.

**Verified in Studio** (new Studio save, desktop view; QA clicked for real on the card, the pictures, the pack rows and the phone's Back, and used a probe LocalScript only to open screens):
1. **Level 1:** the home screen has 11 apps (Bank, Community, Contacts, Garage, Grind Line, Home, Inventory, Maps, Messages, Shopping, Skills) and no Wallpapers. The phone shows its Blue Hour wallpaper.
   - Paint Splash ($300 cash) bought through WallpaperAction at Level 1: $2,000 → $1,700, and on the phone at once.
2. **The Level 2 card:**
   - NEW APPS lists Home, Inventory and Shopping, with no Wallpapers.
   - Shopping's line reads "Buy equipment, wallpapers and icon packs".
   - Every line fits.
   - A real click on Continue closes it.
3. **Phone Studio:**
   - It has two tabs, Wallpapers (first, on) and Icon packs.
   - **The Wallpapers tab:**
     - "In use: Paint Splash. You have 23 of 71." with the filters (All, Owned, Abstract, Animals, City…) and the sections.
     - Paint Splash's page shows "In use / On your phone now". Skate Park shows "Buy for $300 / $300 from your Wallet". Vinyl Fire shows "Buy for [Robux] 10 … through Roblox". Nothing was bought with Robux.
     - A real click on "Use this wallpaper" (Mountain Trail) put it on the phone, and the button turned to "In use".
     - Scrolled to 700, a real click on Mountain Trail opened it large ("‹ All wallpapers"). The phone's Back returned to the list at 700, with Mountain Trail on view and the title still Shopping.
   - **The Icon packs tab:**
     - FREE (6), BUY WITH CASH (9) and ROBUX (9): 24 rows.
     - A real click on Rose Gold Society opened its page, with all 11 icons loaded. The phone's Back returned to the list at the same place (1775), with the Icon packs tab still on.
4. **A link to the old id:** `PhoneController.Open("Wallpapers")` from a probe LocalScript opens Shopping › Phone Studio on the Wallpapers tab.
5. **Kept from Level 1:** Paint Splash, bought at Level 1, shows "In use" at Level 2.
6. **Icon packs load sooner:**
   - All 115 distinct pack pictures in the list were already fetched (ContentProvider status Success), each at 150 px. That includes the 60 off screen that were never drawn, so the background preload ran.
   - Rows scrolled onto the screen were drawn within 0.28 s of game time, and their soft grey tiles went within a second.

**The console** (both slots): no script error.
- Studio's "TexturePack property set failed to upload … PermissionDenied" lines show again, as in section 7. They're Studio's own upload service, also in Gameplay's Plays.
- **New this Play:** 18 lines of "ContentId: rbxassetid://84314350099016 failed … No asset content representation found".
  - That asset isn't used anywhere in the place (ServerStorage, ReplicatedStorage, Workspace, MaterialService, Lighting, StarterGui) or in the repo, and it isn't the shaded tuft's look (122174539430901).
  - It printed around the Level 7 card and QA's arrival at the park, before any tuft was made.
  - Likely an avatar or catalog item loaded at runtime. It's not from 12ab2 or 12q4.

**From QA, 12ab2 and 12q4 can go in the next save.**

## 9. Gameplay's 12ad, the run clubs (main 5dad9eb and the fix dc79f5b), with Interior Design's 12ae (main a0844d0) and Residential's 12ac (main 6390676): all PASS

**Studio = main dc79f5b** in all 189 src scripts, before and after QA's Play (QA's digest 189 / 12428 / 2930651077). Residential's kit and its two rebuilt homes were in Studio: flats block A has 1,559 parts and 40 room lights, and house 1 has 17 blinds and 34 rails. Nothing was saved, and nothing of QA's is left. The tests pass, 404 of 404, and selene finds nothing in the 11 changed files.

### 12ad: each club takes its routes in turn, each with its own limit and rewards
**Why:** Julie: "also the run club is approved", the proposal as drafted.

**By reading the code:**
- Each club's routes come from Config/Events in turn: run number (whole hours since the club's offset), round the list. Every server agrees.
- Each run's Active phase is its own route's limit. The view, the reward, the guide, the pacers' spots and the Community card all read the run's own route. No code still reads the old single route.
- The arch fix: every Westbridge finish is 2.5 studs past the arch (64.5 or 59.5, −515), clear of its banner frame, and a test guards it.
- The achievements and the People app's runs count both clubs.

**The nine routes, against the approved table** (by QA's Lune read of Config/Events):

| Club | Route | Checkpoints | Length (studs) | Limit | Fitness XP | XP |
|---|---|---|---|---|---|---|
| Maplewood | 1. The Park Loop | 31 | 632 | 75 s | 65 | 16 |
| Maplewood | 2. Main Street and the Community Center | 35 | 993 | 120 s | 100 | 25 |
| Maplewood | 3. Main Street Shops | 25 | 788 | 90 s | 80 | 20 |
| Maplewood | 4. The Green and Birch Ct | 26 | 1,048 | 120 s | 110 | 27 |
| Westbridge | 1. Over the Bridge | 26 | 525 | 60 s | 55 | 14 |
| Westbridge | 2. The Commons Loop | 34 | 1,052 | 120 s | 110 | 28 |
| Westbridge | 3. Commons East | 21 | 633 | 75 s | 65 | 17 |
| Westbridge | 4. Commons West | 27 | 830 | 105 s | 85 | 22 |
| Westbridge | 5. Town Hall and the Lake | 26 | 754 | 90 s | 80 | 19 |

Limits and rewards match the approved table. Each length is the table's plus about 14 studs, the walk from the meeting point to the first checkpoint, and Westbridge's 2.5 more from the fix. Maplewood requires Level 3 and runs on the hour; Westbridge requires Level 11 and runs at :30, from the running arch (62, 0.8, −500).

**Verified in Studio** (a new Studio save at Level 11, calls off, desktop view):
1. **The Community card** (Events tab):
   - Maplewood: "NEXT RUN · ROUTE 1 OF 4", "The Park Loop · 177 m · 1:15 to finish", "Up to 75 s, after 1 min to gather", "+65 Fitness XP · +16 XP".
   - Westbridge: "NEXT RUN · ROUTE 3 OF 5", "Commons East · 177 m · 1:15 to finish", "Up to 75 s", "+65 Fitness XP · +17 XP", "Level 11 and up · you can join".
   - Both turns match the clock for the next runs (15:00 → Maplewood 1; 15:30 → Westbridge 3).
2. **The dev panel's picker** (real clicks): ▶ steps through all 11 choices in order and wraps: "Maplewood · next route", Maplewood's 1–4 by name, "Westbridge · next route", Westbridge's 1–5. ◀ steps back the same way.
3. **Westbridge's route 2, all by real clicks** ("In 5 min", "Run Club now", "Start run"):
   - The reminder read "⏰ Westbridge Running Club starts in 5:00 at the running arch on Westbridge Commons: The Commons Loop".
   - Gathered at the arch. The run took route 2 (34 checkpoints, 120 s).
4. **Every route run to the finish:** a probe LocalScript walked each route with Humanoid:MoveTo. Its walk speed was set from the game clock's rate (0.38 of real here), so the real speed was about 17 studs/s; the server's limit is 24. The other eight were started with the picker's own message (StartEvent, the club, the mode, the route).

| Run | Reminder names it | Checkpoints | Real time / limit | Reward |
|---|---|---|---|---|
| Westbridge 2. The Commons Loop | ✓ | 34 / 34 | 68.7 s / 120 s | +110 Fitness XP, +28 XP, 1,052 studs; Fitness 2; First Steps earned |
| Westbridge 3. Commons East | ✓ | 21 / 21 | 39.6 s / 75 s | +65, +17, 633 |
| Westbridge 4. Commons West | ✓ | 27 / 27 | 54.5 s / 105 s | +85, +22, 830 |
| Westbridge 5. Town Hall and the Lake | ✓ | 26 / 26 | 50.2 s / 90 s | +80, +19, 754 |
| Westbridge 1. Over the Bridge | ✓ | 26 / 26 | 34.8 s / 60 s | +55, +14, 525; Neighborhood Runner earned (5 runs) |
| Maplewood 1. The Park Loop | ✓ | 31 / 31 | 45.8 s / 75 s | +65, +16, 632 |
| Maplewood 2. Main Street and the Community Center | see the note below | 35 / 35 | 61.2 s / 120 s | +100, +25, 993; Fitness 3 |
| Maplewood 3. Main Street Shops | ✓ | 25 / 25 | 46.2 s / 90 s | +80, +20, 788 |
| Maplewood 4. The Green and Birch Ct | ✓ | 26 / 26 | 62.3 s / 120 s | +110, +27, 1,048 |

   - Every Westbridge finish counted. The walker never stuck on any route; its one stop, at the Park Loop's first leg, was QA's start north of the fountain with the fountain in the straight line.
   - On Main Street Shops a pacer waited at the route's new spot on the Main Street side of the fountain (−150.1, −93.5), by the configured (−148.5, −94).
5. **A real scheduled run, with no dev tools:**
   - At 14:55 the reminder named "The Park Loop", the 15:00 run's turn.
   - At 15:00 the gathering took QA in at the fountain, and the run started on route 1 (31 checkpoints).
   - QA didn't run it: the status went to "Left", with no reward.
   - The next run then showed route 2.
6. **My Fitness:**
   - Runs finished 9, distance 2.0 km, and 750 Fitness XP (the nine rewards add to 750).
   - "Finish a Maplewood Running Club run: +65 to +110 Fitness XP (longer routes give more)." and "Finish a Westbridge Running Club run: +55 to +110 Fitness XP (longer routes give more)."
7. **Achievements:**
   - First Steps reads "Finish your first Running Club run." First Steps and Neighborhood Runner are earned.
   - Dedicated Runner shows 9 / 15 runs, so Westbridge's runs count with Maplewood's. Community Regular shows 1 / 2 activities.

**Two notes on the dev tools, not 12ad's** (both from before 12ad):
- "In 5 min" pressed within 5 minutes of a scheduled run starts a test run after that run, so the clock shows the scheduled run instead (EventClock.at). The reminder that came for Maplewood's route 2 was the scheduled 15:00 one ("4:39 … The Park Loop"). "Run Club now" still took route 2.
- "Run Club now" does nothing while the last test run is still showing Completed (devStart). "In 5 min" first works at any time.

### 12ae: inside a home, its blinds raised and its lights on, on that player's screen only (Interior Design, main a0844d0)
**By reading the code:**
- InteriorController checks every 0.25 s which home's HomeFloor the player's root is over (0.5 in to enter, 1 out to leave).
- Inside, it hides the HomeBlind cloths, raises each bottom bar to just under its cassette, and switches each HomeLight on with Neon.
- Leaving puts back exactly what it saved. Parts streaming in while inside are treated the same.
- Nothing goes to the server or the save.

**Verified in Studio:**
- **Flat A1:** InteriorController.current() named flat A1. All 7 blinds hidden, all 7 bars meeting their cassettes, and all 8 lights on and glowing. Flat A2 and house 1 unchanged. QA's picture shows the ceiling lights glowing and the window clear.
- **Back outside:** current() was none, and flat A1 back as before: blinds drawn, bars down, lights off.
- **House 1, ground floor and upstairs:** all 17 cloths hidden and all 17 bars under their cassettes. No lights yet, as planned. Townhome 1 and flat A1 unchanged.
- **Leaving the house:** all back as before.

### 12ac: the flats' room lights and the house's blind cassettes (Residential, main 6390676)
In Studio as Residential reported:
- Flats block A has 1,559 parts, with 8 room lights in each of its five flats.
- House 1 has 17 blinds, each with its cassette and bottom bar (34 rails).
- The lights and bars work with 12ae as above.

**The console:** no script error.
- Studio's TexturePack upload lines show again, as in sections 7 and 8.
- The known rbxassetid://203785492 type warning (the test checklist's) shows too.
- The 84314350099016 lines of section 8 did not show this time.

**From QA, 12ad, 12ae and 12ac can go in the next save.**

## 10. Gameplay's rename: the Community achievements' group is "Neighbors" (main ec826af): PASS

**Why:** QA's wording point in section 9. Running Mates and Community Regular count both clubs' runs, but they sat under "Maplewood community". Julie chose "Rename after the save" (version 116 is saved without it).

**By reading the code:**
- Running Mates, Community Regular and Good Neighbor have the group "Neighbors" in Config/Achievements. Ids, requirements and the save are unchanged.
- Nothing keys on the group's text: the Community app groups the list by it, and the unlock card shows "{rarity} · {group}".
- The old name is gone from src. "Maplewood Community Center" stays, as the building's name.
- The tests pass, 404 of 404, and selene is clean.

**Verified in Studio** (Studio = main ec826af in all 189 src scripts, before and after; QA's digest 189 / 12428 / 15347660; a new Studio save at Level 11; nothing saved, nothing of QA's left):
- **The Community app's Achievements list** (a real click on the tab): "🤝 COMMUNITY · NEIGHBORS (0/3)", with Running Mates, Community Regular and Good Neighbor under it.
- **The unlock card:** Community Regular was earned for real, after a Maplewood run (The Park Loop, +65 / +16) and an Evening Social stayed to the end. The card read "ACHIEVEMENT UNLOCKED", "Community Regular", "Bronze · Neighbors". The card shows the rarity, not the category, so it reads "Bronze · Neighbors", not "Community · Neighbors".
- **The console:** no script error, only Studio's TexturePack lines and the known 203785492 warning.

**From QA, the rename can go in the next save.**

## 11. Residential's re-planned homes (12ac, main 4d3ea93): PASS, with one note for Residential

**What it is:** townhomes 1–4, house 1 and block A rebuilt to Julie's approved plans ("floor plans are approved"), with the room lights that 12ae switches on. Not saved yet.

**Verified in Studio** (Studio = main 4d3ea93: src is unchanged since ec826af, QA's digest 189 / 12428 / 15347660 before and after; the kit's Residential is the same as the one on disk, 128,264 bytes; one Play, nothing saved, nothing of QA's left, and edit mode unchanged afterwards):
- **The builder's own checks** (`Residential.check()` and `measure()`, read in edit mode from a detached copy of the kit):
  - Every flight's rise is 0.58 (at most 0.6) and its going 1.00 (at least 1.0). The headroom is 9.8 and up in the townhome and block A.
  - The house's two headroom readings (0.4 and 0.5) are the checker's known fault on turned homes. QA walked both of the house's flights, up and down, without the character catching.
  - Every route is 2.8 clear or more.
  - The parts are 580, 568, 568 and 573, then 604 and 1,494, as Residential's. The room lights are 13 in each townhome, 11 in the house and 40 in the block (8 a flat), none casting a shadow.
- **The five Test entry doors,** opened with their prompts as a player would: townhome 1's front and back, block A's entrance, flat A2's front door and house 1's front.
  - Each one opened.
  - The entrance's glass clears, and its prompt closes it again: solid, with its own transparency back.
- **Walked as a player, tread by tread, up and down:**
  - townhome 1's four flights, floor 0 to floor 2;
  - house 1's two flights and their landing;
  - block A's four flights, floor 0 to floor 2, to A4's and A5's doors.
- **Every room reached:**
  - townhome 1: all 13 light spots;
  - house 1: all 11;
  - flat A2: all 8, the bathroom by its passage, and the laundry closet's door.
- **The lights and blinds, inside:** only the home the player is in.
  - Townhome 1: 13 of 13 lights lit, 10 of 10 blinds up.
  - House 1: 11 of 11 lights lit.
  - Flat A2: 8 of 8 lights lit, 7 of 7 blinds up.
  - Every other home stays dark, with its blinds drawn. The core and the lobby count as no home.
- **On leaving** (townhome 1's back garden, the edge of house 1's porch, A2 out to its landing): every home dark, every blind drawn.
- **Performance:** QA's repeat of the 17 residential views is within 0.1% of Residential's, recorded with the counts in HOME_PROTOTYPES_MEASURING.md's results. The townhome is over its share of the parts budget (about 572 against about 250), as Residential's checkpoint says. The copy test, frame time and the phone readings are still to come.
- **The console:** no script error. The rest is all known:
  - Studio's TexturePack lines;
  - the three asset-hash lines;
  - the 203785492 warning;
  - ResidentService's own "plan ran out" notes.

**A note for Residential** (not a fault of the re-plan; the terrace was the same before this rebuild):
- **The townhomes' back terraces can be entered from Market Street.**
  - Walking into the terrace's street edge climbs it. The edge is 0 to 5.99 (wall, parapet, coping and railing), and the sidewalk is at 0.8.
  - The character's Humanoid goes into Climbing and lands on the terrace. It did so twice in two tries: on the back door's line and in the middle.
  - A jump clears the edge too: 6.4 studs at JumpPower 50.
  - If the terraces should be the owner's only, the edge needs to stand higher than a jump, or carry an invisible guard. That's Residential's and Julie's call.
- **For information:** Roblox's pathfinding finds no path through some 2.8-stud doorways: townhome 1's main bedroom on floor 2, and flat A2's bathroom passage and Bedroom 1. A player walks through them. It would matter only if characters were ever led through homes by pathfinding.

**From QA, the re-planned homes can go in the next save.**

## 12. Gameplay's Wave A checkpoint 2 (main e539a85) and World's 12ag (main 50b38ad): both PASS

**What they are:**
- **Checkpoint 2:** Level 11's next 10 Westbridge jobs, each with its own area and lock from World's audit, priced by the approved pay and XP framework. The two window jobs (Mr. Ortiz's front windows, Mr. Hayes's office windows) are pending, as exceptions for Julie.
- **12ag:** Linden Court's lane and sidewalks, ask A's strip along the Loop, the townhomes' courtyard and the south row's planning block, to sheet 35 (Julie: "floor plans are approved").

Neither is saved yet.

**Verified in code** (main e539a85; the only src change since ec826af):
- **Tests:** `lune run tests/run.luau`: 405 passed, 0 failed.
- **Lint:** `selene src`: 0 errors. Its 2 warnings are old, in files e539a85 doesn't touch: `name` shadowed in src/kit/Apartment.luau, `level` in src/server/Services/ProfessionalService.luau.
- **The 9 modules** (Jobs, Floors, Grounds, Items, Leaves, MessageTexts, NPCs, Windows, JobService) are Gameplay's bytes and sha1s.
- **The prices follow the framework** ($125 a minute of the time; XP 70 a minute of the time plus 25 s, times 1.1 for the sweeps' factor; rounded to 5):
  - 75 s: $155 and 115 XP.
  - 90 s: $190 and 135 XP.
  - 105 s: $220 and 165 XP.
  - 135 s: $280 and 205 XP.
  - The two pending window jobs are $125 and 110 XP, and $65 and 70 XP.
- **QA's call simulator on e539a85: 16 of 19 pass** ([call-sim/RESULTS_E539A85.md](call-sim/RESULTS_E539A85.md); CALL_SELECTION_SIMULATION.md section 2).
  - W1 passes: 0 offers of a pending job in 847,250 picks.
  - R1, R3 and R12 fail only for the count: 28 Westbridge job types now share about 35 calls a session, and five managers share the dealer details. Each job type rings in at least 72% of fifty-call sessions. QA's new figures are with Executive Development; they don't hold up the save.

**Verified in Studio** (Studio = main e539a85's src, digest 189 / 12430 / 500052027, with World's 12ag build: ResidentialStreets 28,719 bytes, sum 2454498025, the same as main 50b38ad. One Play on a new Studio save (API access is off), nothing saved, nothing of QA's left, edit mode unchanged afterwards):
- **How:** Level 11 and 5 stars by the dev panel.
  - Each job was rung by the dev panel for its customer and accepted on the phone's call.
  - QA's walker then went to the site and worked it to the reward. It takes the nearest spot each time, at the tool's reach and at 90% of the rate the server allows. The game's own client clears what the player passes over, as for any player.
  - Times are game time, with the Play camera pointed up from high above the player (game time ran at 1.00 of real time).
- **The 10 jobs ring, arrive and finish end to end.** Each call names the work. Each pays the framework's price, plus the 20% tip for 100% quality.

| Customer | Job (the call's words) | Spots (by step) | Paid | QA's time (Gameplay's) |
|---|---|---|---|---|
| Mr. Ortiz | a sweep of the staging and the pickup hall | litter 63, then sweep 53 | $220 + $44, 165 XP | litter 43 s; the sweep wasn't timed cleanly (103.9 s) |
| Mr. Ortiz | a cleanup of the west lot | 104 | $155 + $31, 115 XP | 41.5 s (77.2 s) |
| Mrs. Becker | a cleanup of the west lot | 116 | $155 + $31, 115 XP | 47.2 s (78.6 s) |
| Mrs. Becker | pressure washing the service strip | 227 | $155, 115 XP (finished at 92%: no tip) | not timed cleanly (72.2 s) |
| Mrs. Becker | a sweep of the cross aisle and the front office | litter 122, then sweep 102 | $280 + $56, 205 XP | 95.8 s (140.1 s) |
| Mr. Sawyer | pressure washing the car park's north half | 248 | $155 + $31, 115 XP | 48.3 s (79.6 s) |
| Mr. Sawyer | pressure washing the car park's south half | 241 | $155 + $31, 115 XP | 47.0 s (78.2 s) |
| Mr. Sawyer | a cleanup of the car park | 126 | $190 + $38, 135 XP | 45.9 s (84.0 s) |
| Mr. Sawyer | a cleanup of the outdoor yard and the staff lot | 115 (yard 12, staff lot 103) | $190 + $38, 135 XP | 62.5 s (89.1 s) |
| Mrs. Bennett | pressure washing the portico and forecourt | 135 (deck 19, ramp 13, landing 10, forecourt 93) | $190 + $38, 135 XP | 67.9 s (92.5 s) |

- **Both sweeps do the litter first** ("Pick up the packing litter"), then "Sweep the floor".
- **Each finish counts once,** read from the server's own save after each job: Stats.ByJob +1 for the job, and +1 in the customer's contact byJob. After the first five, the Wallet held $977, the sum of the five.
- **The service wash's 16 missed spots were the walker's, not the job's.** The walker reached 211 of 227, then boxed itself in behind the dumpster and pallets at the bin pad's east end. A scan at waist height shows the walk open, 4 studs wide between the fence and the wall, and the character walked out freely. Move On then finished the job at 92%, as the 85% minimum allows.
- **Each job stays inside its area.** Every spot was checked against Config's areas and keep-outs:
  - **The staging strip and the pickup hall:** nothing in the dock lanes (x −466 and east; the easternmost spot is at −467.2) or under the pickup counter's ServicePoint.
  - **The cross aisle and the front of house:** nothing in the dock or fleet lanes, at the will-call or reception ServicePoints, or behind the reception desk.
  - **The two west lots:** inside their stalls (and Produce's walkway), never on the Loop.
  - **The service strip:** the raised walk and the bin pad only. Nothing in the refrigeration yard.
  - **The car park's halves:** they meet at z −823 (north −843.2 to −823.8, south −822.2 to −802.8).
  - **The yard and the staff lot:** their two areas only.
  - **The portico:** the deck at 2.6, the ramp following its slope from 2.5 down to 0.9, the landing, and the forecourt at 0.8.
- **The two window jobs never ring.** Both are marked pending.
  - With Mr. Ortiz and Mr. Hayes both known, neither job is in CallService.callableJobs or offersFor. Mr. Ortiz's five other jobs and Mr. Hayes's warehouse sweep and forecourt leaves are offered, as are all 10 new jobs.
  - QA's call simulator (W1): 0 offers of either in 847,250 picks.
- **The shared locks hold, as another player sees them** (read from the server's JobService while each ran):
  - **During the north wash:** "Sawyer Lumber car park" is reserved, so the north wash, the south wash and the car park cleanup have no free site. The staff lot and yard stays free.
  - **During the portico wash:** "Westbridge Town Hall forecourt" is reserved, so the forecourt leaves has no free site either.
  - **Released at a finish:** nothing is reserved afterwards.
  - **Released at a quit:** the car park cleanup was quit at 31 of 126 ("Assignment abandoned · −1 ★"), which freed the car park. Rung again, it started at 0 cleared, with 126 spots.
- **The console:** nothing from the jobs. The rest is all known:
  - Studio's TexturePack lines;
  - the asset-hash lines;
  - the 203785492 warning;
  - the data store lines with API access off;
  - ResidentService's and PedestrianService's "plan ran out" notes.
- **12ag in edit mode:**
  - Linden Court has 19 parts, ask A's strip 3, and the courtyard 282, with 4 lamps, none casting a shadow.
  - Market's south sidewalk is cut at the mouth: 5 clones marked with the builder's ResidentialStreetsLindenCut attribute.
  - Site 27's planning block is resized, and the greybox pieces are set aside in ServerStorage.
- **12ag walked in the Play** at walking pace, with no stop anywhere:
  - **Linden Court:** both sidewalks and the end walk, level at 0.8.
  - **Block A's wall:** walked along at x −389; its window sills never caught the character.
  - **The mouth:** Market's cut sidewalk, both kerb ramps and the zebra (down to 0.2), both ways.
  - **The courtyard:** both walks (0.32), their four ramps up to Linden's sidewalk and ask A's strip, and the cross path.
  - **Ask A's strip:** its whole length, and its kerb ramp down to the Loop.
- **12ag: the homes' doors and the overlaps** (Executive Development's ask; read-only in edit mode after the save of version 119, Studio = main 81458f5: pathfinding, rays and overlap queries, nothing changed):
  - **The townhomes' front doors face the courtyard.** Each one opens onto its front garden, then through its gate (5.6 clear between the piers) onto the courtyard walk. That walk is their way in.
  - **From each of the four front doors,** pathfinding goes out through the home's own gate and on to:
    - Linden Court's west sidewalk (96–161 studs);
    - the mouth on Market Street (103–169);
    - ask A's strip (35–99).
  - **Block A's entrance** (its paving at z −982.5) connects to Linden Court's east sidewalk (52 studs), the mouth (108) and the courtyard walk (139). The flats' own doors are inside, off the core. In edit mode the entrance glass is shut; in the game its prompt opens it (section 11).
  - **House 1's front door** (Willow Crescent) connects to the mouth (135 studs).
  - **Overlaps,** for all 304 of 12ag's parts against everything else:
    - the 8 gate piers, 0.15 into the courtyard walk (and one into its ramp), as planned;
    - the 6 birches' trunks, set 2 into the ground, as planted;
    - townhome 1's three boxwoods, which reach about 0.4 over the east edge of ask A's strip at z −981 to −978. They don't collide, so this is a look only: Residential's or World's call.
  - Nothing else overlaps.

**For Gameplay's information** (not faults):
- **A fast player beats the measured times.** QA's walker took 54–73% of Gameplay's times. It takes the nearest spot every time, so its times are a fast player's, not the steady player's the framework prices by. No change asked.
- **Pathfinding can't get from the pickup hall into the staging strip.**
  - The sorting table and conveyor close the strip's north end, and the 3-stud gaps between the racks are too narrow for Roblox's pathfinding grid.
  - A player gets in round the dock side (QA's walker went that way, at x −462).
  - It would matter only if characters were ever led there by pathfinding.

**For World Development's information:**
- **The walker wedged itself in Westbridge Produce's van bay pickup cage** (about x −479, z −489) while walking from the pickup hall toward the staging strip.
  - It couldn't walk out: its move direction stayed at zero.
  - Moved 4 studs, it walked normally.
  - Worth a look, in case a player can get caught there too.

**From QA, checkpoint 2 and 12ag can go in the next save.**

## 13. Gameplay's Level 12 six (main 5c3bca0 + 0af431d), the two window jobs (main b4e0e00) and World's two cage gates: PASS, with serving's marks still to see

**What they are:**
- **Level 12's six:** the produce, parcel and linen rounds, the laundry collection, the event tear-down and serving at an event. Each is priced by the framework.
- **The two short window jobs, now offered:** Mr. Ortiz's Warehouse Front Windows (60 s) and Mr. Hayes's Office Windows (30 s).
- **World's two cage gates:** Westbridge Produce's van bay pickup cage and Sawyer Lumber's warehouse pickup cage, both made solid.

None of it is saved yet.

**Verified in code** (main b4e0e00):
- **Tests:** 406 of 406 pass. **Lint:** `selene src` gives 0 errors.
- **The framework tool** agrees with all six and both window jobs. Nothing is pending.
- **QA's call simulator on b4e0e00:** 15 of 18 pass ([call-sim/RESULTS_B4E0E00.md](call-sim/RESULTS_B4E0E00.md)).
  - The window jobs ring in 85.5% and 95.5% of fifty-call sessions.
  - R1, R3 and R12 fail only for the count, as in section 12. They pass on QA's proposed figures, which are with Executive Development and don't hold up the save.

**Verified in Studio:**
- **Studio = main b4e0e00:** all 9 modules equal the disk by bytes and sum. The digest is 187 / 12332 / 2247037004.
- **The Play:** one Play on a new Studio save (API access is off). Nothing was saved, nothing of QA's was left, and Edit was unchanged afterwards (the same digest).
- **The test character:** Level 12, the Cruiser bicycle with its basket and panniers (4 places), all six customers introduced.
- **How each job ran:** rung from the server's call (CallService.ringJob) and accepted on the phone's call. QA's driver then went to each spot and worked it to the reward.

**Each job rings, is accepted, arrives and pays its price:**

| Job | Pay and XP | Tip at 100% |
|---|---|---|
| Produce Round | $155, 140 XP | |
| Parcel Round | $155, 140 XP | |
| Linen Round | $155, 140 XP | |
| Laundry Collection | $155, 140 XP | +$31 |
| Event Tear-Down | $220, 165 XP | +$44 |
| Event Serving | $190, 150 XP | +$38 |
| Warehouse Front Windows | $125, 110 XP | +$25 |
| Office Windows | $65, 70 XP | +$13 |

The three rounds without a tip came in over the target time (85% quality) because QA's driver stalled at doors and rode slow legs. The job didn't cause it. The times are Gameplay's measured ones: QA's driver isn't a player.

**The six jobs:**
- **The rounds:**
  - Every package went to its counter inside the business: The Copper Spoon's receiving door, Maple Market, the Community Center's lobby, Spoke & Pedal, Threads, Hartwell Hardware, Town Hall's reception, Brightwater Linen and Star Laundry.
  - The shop front doors are shut until opened by their prompt, as for any player.
- **The event lawn's lock:** during the tear-down, setup, tear-down and serving are all closed to every other player. JobService.isFree is false for anyone but the holder.
- **Tear-down:**
  - All 45 pieces (40 chairs, 5 cocktail tables) are out at the start.
  - The lawn is empty at the end.
- **Serving:**
  - The 40 chairs and 5 tables stay out throughout.
  - The 20 plates go onto the cocktail tables at the 3.42 top and come off again.
  - Step 2's guide points to the lawn (110, 0.1, −601.2).

**The two window jobs:**
- **Warehouse Front Windows:** all 161 marks in each of its two steps can be reached on foot, from the forecourt and the west walk.
- **Office Windows:**
  - All 136 marks (68 a step) can be reached on foot.
  - They are all on the office's south curtain wall and the drivers' window: x −285.5..−226.9, z −800.5.
  - None stands in the courier lane (x −226..−207). The east-most column stands 0.9 studs west of the lane's edge.

**World's two cage gates:**
- **Produce:** walking from the van door to the sorting hall along the cage's gate face (1.5 studs off it), and again angled into the face, the character slides past without stopping. No pocket.
- **Sawyer:**
  - Up the warehouse walkway to the gate, then pushed into it at z −837.8, −839.2 and −840.6.
  - The character stops at x −476.9, 0.7 studs short of the gate, each time.
  - It walks away freely.
- The walker that wedged itself in the produce cage in section 12 can't get in now.

**Still to see:** serving's plate marks after Gameplay's 350dde1 (WorkController). It puts the marks on the table tops (3.42), not the grass. It isn't in Studio yet. QA sees it in one short Play once Gameplay has applied it. The server's plate spots are already at 3.42, so only the marks drawn on screen change.

**From QA, Level 12's six, the two window jobs and the two cage gates can go in the next save.** Serving's marks wait for that short Play.

## 14. The next Studio turn's code checks (main 81a31c7, after version 121): PASS, with one XP question for Gameplay

**What's in it since b4e0e00:**
- the new phone (372503a) with the card medals' server side (a11333a) and MedalView (9b6a075);
- the run notices and the Westbridge banner (53a40aa, 9ecc71b);
- serving's plate marks on the table tops (350dde1);
- Level 12's nine with their added work (2590422);
- Level 11's ready ten, the two $700 tools and the ten bicycle deliveries, all pending (d3f854c, f8cf221, e65fda9);
- the Known Around Westbridge medal (59433b2).

None of it is in Studio yet. Its Studio checks are in [QA_CHECKLISTS_LEVEL11_AND_PHONE.md](QA_CHECKLISTS_LEVEL11_AND_PHONE.md).

**Verified in code**, on a clean checkout of 81a31c7, so no uncommitted work in the shared folder is mixed in:
- **Tests:** `lune run tests/run.luau`: 471 passed, 0 failed.
- **Lint:** `selene src`: 0 errors. The 2 warnings are the old ones in Apartment and ProfessionalService.
- **The framework tool** (`tools/pay-xp/framework.luau`):
  - Every pay matches the framework.
  - Every pending job is priced by the framework at its estimate. Its measured time sets the final price.
  - The Maplewood check passes: Westbridge's lowest is 70.0 XP a minute against Maplewood's best of 61.3 (+14%).
- **QA's call simulator on 81a31c7: 16 of 19 pass** ([call-sim/RESULTS_81A31C7.md](call-sim/RESULTS_81A31C7.md)).
  - **W1 passes** with all 20 new jobs pending: 0 offers of one in 847,250 picks, and 0 rung.
  - **R1, R3 and R12:** the same figures as on b4e0e00. They fail only for the count, as in sections 12 and 13, and QA's proposed figures are still with Executive Development.
  - **Nothing live changed:** the 20 new jobs don't ring until they're measured and released.

**For Gameplay: the added work's XP.** Pay is right, and nothing is wrong in the code. With their added steps, eight of Level 12's live jobs now take the framework's +10% for steps. Their XP stays at Julie's approved figures:

| Jobs | XP now | The framework |
|---|---|---|
| Market Restock, Dry Goods Run, Shop Parcels, Hartwell Restock, Event Catering Drop, Garment Collection, Fresh Linen Delivery | 205 | 225 |
| Kitchen Supply Run | 135 | 150 |

Whether the steps factor applies to added work is Gameplay's call, at its measuring turn. The five below their call times wait for Julie's answer on pay in any case.

**Prepared for the Studio turn** (QA's scratch, Play only, nothing left in Edit):
- **The round driver**, now with:
  - shop doors opened by their prompt;
  - a stop command, so a cancelled job's driver doesn't keep walking;
  - window panes worked from a stand point 2.5–5 out, not the glass.
- **The server probe:** commands through a StringValue, since attributes refuse strings over 50 characters. It can ring, cancel, list the job's spots and read the locks for others.
- **A frame-rate and memory reader** for Event Setup's 100 chairs at iPhone 7 size.
- **A fit check for the phone's screens:** text that doesn't fit, buttons off screen or under 44 px, overlapping labels, any "R$".
- **The furnished walk's stand-ins:** Residential's script plus Interior Design's flat A2 bath, toilet and basin (3b8ef52), 37 pieces.

**Added: Studio holds main 3b8ef52's src** (Gameplay, from 11:08). Two src commits come after 81a31c7: Level 12's five at the framework's pay for their measured times (c7f8841) and a phone fix (6cf26fd). Re-checked on a clean checkout of 3b8ef52:
- **Tests and lint:** 471 passed, 0 failed; selene gives 0 errors.
- **The five match the framework:**

  | Job | Pay and XP |
  |---|---|
  | Event Catering Drop | $250, 185 |
  | Hartwell Restock | $250, 185 |
  | Garment Collection | $155, 130 |
  | Kitchen Supply Run | $125, 110 |
  | Fresh Linen Delivery | $125, 110 |

- **Three keep Julie's approved figures by Executive Development's decisions (2026-12-23),** written beside them in Config/Jobs. They're decisions, not faults:
  - Market Restock keeps $315 and 205 XP at its measured 135 s; the framework would give $280.
  - Dry Goods Run and Shop Parcels keep 205 XP; the steps factor would give 225.

  That answers section 14's XP question for these three. The other five no longer differ.
- **The simulator** is unaffected: these are Level 12 jobs, and it runs Level 11's calls.

**Corrected by Executive Development's answers (2026-12-23), sent to Gameplay:**
- The framework's +10% XP for steps applies to added work.
- Market Restock, Dry Goods Run and Shop Parcels follow their measured times. So the three "keep Julie's figures" above stand only until Gameplay sets them, and QA checks the figures Gameplay sets in the Studio turn.
- Both jobs of each shared route stay, and a player offered one of a pair isn't offered the other.
- A bicycle delivery still under 70 s after its added work stays pending for Julie. That's not a failure.

QA_CHECKLISTS_LEVEL11_AND_PHONE.md is updated to match.

## 15. The ten bicycle deliveries switched on, and the shared-route rule (main 1bd90b9): PASS

On Executive Development's order (2026-12-23). The run used a clean checkout of 1bd90b9, with one change in QA's scratch copy only: the ten not pending. Nothing in the game was changed.

**Code on 1bd90b9:**
- 471 tests pass; selene gives 0 errors.
- Dry Goods Run and Shop Parcels are at $315 / 225; Market Restock is at $315 / 205.
- The shared-route rule: Produce Order is `outgrownBy` Market Restock, and Kitchen Ingredients is outgrownBy Kitchen Supply. `Calls.outgrown` leaves the smaller job out of CallService.offersFor and callableJobs once the bigger one can ring for that player.

**Level 11, with the ten on** ([call-sim/RESULTS_1BD90B9_BIKES_ON.md](call-sim/RESULTS_1BD90B9_BIKES_ON.md)), 1,000 calls a profile and 2,000 sessions of 50 calls:

| Check | Result |
|---|---|
| Deliveries' share of calls (Calls.isDelivery, the cap's own test) | **12.2% to 23.5%** in the 13 profiles: under Julie's 30% in every one |
| Westbridge's share (R2) | 68% to 72%: passes |
| Repeats (R4) | the same job twice in a row at most 0.5%; the same customer never |
| A new Level 11 player (R9) | every customer met by 34 minutes; the first Westbridge call at 1 minute |
| The customer balance (R11) | at most 2.00× in the pick |
| Pending work (W1) | none of the 10 still pending is ever offered or rung |
| Overall | **16 of 19 pass**, the same three as before |

**R1, R3 and R12 still fail, only on the counts, as in sections 12 to 14.** With ten more jobs sharing the calls, each rings less often:
- R1: the fewest calls for one job type are 6, Parcel Economy on the Cleaning course; on 81a31c7 the fewest were 9.
- R3: the rarest job type rings in 61% of fifty-call sessions; on 81a31c7 it was 75%.
- R12: sessions where every customer with a job of their own calls: 95%, from 98%.

QA's proposed figures for these three are still with Executive Development.

**Level 12, the shared-route rule** ([call-sim/RESULTS_1BD90B9_L12_QUICK.md](call-sim/RESULTS_1BD90B9_L12_QUICK.md), a quick run):
- Produce Order and Kitchen Ingredients rang in **0%** of sessions, in all seven session types.
- Market Restock rang in 32–42% of sessions, and Kitchen Supply in 29–34%.

**At Level 11, before the bigger jobs unlock:** Produce Order rings in 63–73% of sessions, and Kitchen Ingredients in 61–65%. So the smaller job is there until its bigger version can ring, then gives way. PASS.

## 16. QA's Studio turn, step (5) (Studio = main 31ebd31's src): the phone and 15 jobs PASS, with one phone fault sent to Department 12

These were Plays only: nothing was saved and nothing changed in Edit. The Edit digest was 199 / 13185 / 1631071950 before and after. The device emulator is back to default, and the quality levels were only read. The test save was realistic: Level 12, cash, the Cruiser bicycle with its basket and panniers, all 16 Westbridge customers introduced, and a varied avatar.

**The phone, on the iPhone 7 and the iPhone 17 Pro, upright and sideways, all 12 apps: PASS**
- Nothing is cut off or off screen, and no "R$" anywhere.
- The only small buttons are the ones the small sideways phone is designed with (22–28 px Back, tabs and filter chips).
- The medal page: 16 medals, drawn, with the "Show on my card" switch.
- Shopping:
  - Bigger and Smaller re-arrange at once: Clothing went from 2 columns to 3, and back.
  - No join line on the shelves; the stripe sits inside the round corners.
  - The Confirm sheet fits.
  - A double tap on Confirm charged $75 once.
  - The Wallet row reads "Clothing purchase · 2:11 PM" on one line.
- The Pro Push Broom and the Pro Litter Picker: $700, "✓ Level 11", "Coming soon". Each is shown on the jobs it is used for: the picker for Grounds and Yard Cleanup, the broom for Floor Sweeping.
- The job card on the iPhone 7 sideways: "Step 2 of 3 · Set a plate at each place", and "Finish job ✓" fits (148 × 23 px).
- The medal notice with the small phone up and a bike owned: First Steps was earned while the phone was open. The notice waited, then showed 1.2 s after the phone closed, at the bottom left, with nothing cut off. PASS.
- **Fault, sent to Department 12:** a missed or declined call leaves the phone open on the last app.
  - To reproduce: close the phone while it remembers an app (Shopping › Pro Litter Picker), and a call rings, so the phone opens itself.
  - The call rings out after about 13 s, and the phone stays up on that app.
  - Cause: PhoneController's rang-out and Decline branches put the phone away only when `state.appId == nil`.
  - Accepting through the phone is fine.
- **Look item, not sent:** the Home app's floor plan has very small tap targets on both phones (Bookshelf 18 × 4 px, TV 34 × 5, Floor lamp 10 × 6), and some labels overlap ("Bed"/"Bed", "Rug"/"Coffee table").
- **Not measured:** each app's frame rate at 60 fps. Studio stayed behind other windows: the access request to bring it forward got no answer, so the readings are background ones (13–30 fps) and aren't a measurement.
- **Still to check after the uploads:** the medals' pictures, Julie's six Shopping photos, the event photos and the broom's picture. None is uploaded yet, so the tiles show emoji and the medals are drawn. This is as expected, not a fault.

**One full run of each measured job: 15 of 15 PASS, end to end**
Each job: ring, accept, work, reward, then the Wallet rows (job pay and tip). Every reward was Perfect, quality 100.
- These runs placed the player beside each spot, so they check the flow, the steps, the pay and the XP. They are not timing runs.
- The times stay Gameplay's, measured walking at 57–60 fps. None of the offered jobs' measured times equals its minSeconds: Windows 120 against 50, the lawn 75/60, the Sawyer sweep 75/50, the Spa windows 75/30, Setup 240/90, Tear-Down 100/45 and Serving 85/50.
- The server times the minimum on the wall clock (os.clock), so with Studio in the background a reward can come sooner in game time than the minimum. That isn't a fault.

| Job | Customer | Steps | Paid, XP |
|---|---|---|---|
| Store Front Windows (MR④) | Mr. Dawson | 2 | $250, 185 |
| Corner lawn (#22) | Mr. Dawson | 1 | $155, 115 |
| Sawyer store and warehouse sweep (#10) | Mr. Sawyer | 1 | $155, 115 |
| Spa windows | Ms. Delgado | 2 | $155, 130 |
| Market Restock | Mr. Ortiz | 5 | $315, 205 |
| Dry Goods Run | Mrs. Becker | 5 | $315, 225 |
| Shop Parcels | Mr. Hayes | 5 | $315, 225 |
| Hartwell Restock | Mr. Sawyer | 3 | $250, 185 |
| Event Catering Drop | Ms. Moretti | 6 | $250, 185 |
| Garment Collection | Mrs. Chen | 3 | $155, 130 |
| Fresh Linen Delivery | Ms. Vasquez | 3 | $125, 110 |
| Kitchen Supply Run | Mrs. Becker | 5 | $125, 110 |
| Event Setup (100 chairs) | Ms. Parker | 3 | $500, 340 |
| Event Tear-Down | Ms. Parker | 2 | $220, 165 |
| Event Serving | Ms. Moretti | 3 | $190, 150 |

- **Serving's plate marks (350dde1):** at y 3.45, on the cocktail tables' tops (seen in a capture), not on the grass. PASS.
- **Event Setup's frame rate at iPhone 7 size (666 × 374):** a background reading, not a 60 fps one.
  - 13 fps on the lawn before the job;
  - 7–19 fps during the job;
  - 7–19 during Tear-Down;
  - 7.5–9.5 after the clean-up.
  - The job doesn't drop the rate below the lawn's own background reading. A 60 fps reading needs Studio in front.
- **The walking driver and Store Front Windows:** the walking driver couldn't clear one window spot (229) from where it stood. Gameplay's own walk finished both steps at 119.7 s, so this isn't sent as a fault.
- **R3, for Executive Development:** Mr. Sawyer's seven jobs each ring in 61–70% of sessions, and the test floor moved to 0.6. QA proposes **60%** as R3's figure: the rarest job type rings in at least 60% of sessions. The last run's rarest was 61%.

## 17. QA's short Play after Department 12's turn (Studio = main 31ebd31's src plus Department 12's 8 files): PASS

These were Plays only: nothing was saved and nothing changed in Edit. The Edit digest was 199 / 13184 / 4205981332 before and after. No probe is left, the device emulator is at default, and the quality levels were only read. Department 12's 8 files are ShopArt, ShopView, Events, Hartwell, MedalArt, PhoneController, ShopApps and EquipmentService; 18aca62 is not in Studio.

**On the iPhone 7 and the iPhone 17 Pro:**
- **The medals in colour and grey:** the Achievements tab ("2 of 16"), the grid by group, and First Steps' page. Earned medals are in colour, the others grey with a lock. Nothing is cut off. PASS.
- **Shopping's front page at Level 1 and Level 12, upright and sideways:**
  - All six category photos load: Equipment, Vehicles, Clothing, Accessories, Home & Furnishings and Phone Studio.
  - At Level 1, only Phone Studio shows, with "The next opens at Level 2".
  - At Level 1 on the bigger Pro held sideways, "Phone Studio" stands beside its picture.
  - Nothing is cut off and there's no "R$". PASS.
- **The event cards and pages:**
  - Westbridge Running Club and Evening Social appear under Coming up with their pictures, and Maplewood Running Club under Up next.
  - Both event pages were checked upright on the iPhone 7 (one of Department 12's gaps): picture, time, Get Directions and meeting point all fit. PASS.
- **The two tools in the hand:**
  - The Pro Litter Picker, on a real Grounds Cleanup: texture 138577732251557, with its bag.
  - The Pro Push Broom, while walking on Floor Sweeping (another of Department 12's gaps): texture 79171161996338.
  - PASS.
- **Calls, with Department 12's fix:**
  - A missed call: a phone that was closed but remembered Shopping › Equipment rose for the call and went away when it rang out.
  - A call declined with the phone's Decline button: the phone went away and no job started.
  - A phone the player opened before the call (Wallet) stayed on Wallet after a missed call.
  - PASS: section 16's fault is fixed.
- **The 16 pending Level 11 jobs:** AcademyDocuments, AcademySupplies, CommunityNotices, EventSupplies, HardwareAutoService, KitchenIngredients, OfficeParcel, ParcelEconomy, ParcelPremier, ProduceOrder, SpaBaySweep, SpaBirchLeaves, TownHallWindows, TravelCenterCornerLeaves, TravelCenterShopSweep and TravelCenterWalkLeaves.
  - None is in CallService.offersFor (30 samples of 32 offers).
  - None is in callableJobs, the list the job board uses.
  - None rang in 40 calls rung one after another.
  - PASS.

**Not covered:**
- a real phone;
- the litter picker as another player sees it (needs two clients);
- frame rates at 60 fps.

Gameplay's sky-camera method times job length but hides the world's drawing cost, so Event Setup's true frame rate needs Studio in front. That's Executive Development's or Julie's call.

## 18. QA's section 6 Play (Studio = main 0188eee plus Department 12's two phone changes): the phone changes, both pro tools, the medals, the rig gaps and 18 of the 21 jobs PASS; Spa Windows, the portico wash and Town Hall Documents not finished by QA

These were Plays only: nothing was saved and nothing changed in Edit. The Edit digest was 206 / 13628 / 3144466510 before and after. No probe is left, the device emulator is stopped, and the quality levels were only read (as before: Level01, Level21, QualityLevel10). Every Studio Play is a blank save, so the probes set it up as a player at Level 11 would be: all 33 customers introduced, the Cruiser with both cargo pieces, Level 11 and $2,500. The jobs stat was set to 99 so that one real finished job earns Hard Worker (not SetRuns). Checklist: QA_CHECKLISTS_LEVEL11_AND_PHONE section 6.

**Department 12's phone changes (6.6):**
- **The Home plan:** every number, name and list row opens the place with the same number. PASS.
  - **iPhone 7 sideways:** all 10 numbers and all 10 rows of My home (1 TV to 10 Rug), and Decorations' 3 numbers and 3 rows (Front wall, Over the bed, Desk).
  - **A filled spot:** the $60 Modern Comfort Floor Lamp, bought and arranged in Home. Number 6 and its box turned brown (#92400e) and the header read "Furniture · 1 of 10 spots".
  - **iPhone 7 upright:** all 10 numbers (32×32), rows 1, 5 and 10, and Decorations' 3 numbers and 3 rows.
  - **iPhone 17 Pro, the bigger phone held sideways:** all 10 numbers, all 10 names beside the plan (two columns of five), and Decorations' 3 numbers and 3 names.
  - **iPhone 17 Pro upright:** all 10 numbers, rows 1, 6 and 10, and Decorations' 3 numbers and row 1.
- **The work medals:** PASS.
  - Grey with locks at first.
  - After the 100th job (a real Floor Sweeping), Hard Worker is in colour on the card's row and in Community › Achievements' Work list ("1 of 6", "Earned Dec 23"), and on its own page ("Earned December 23, 2026").
  - The other five stay grey with locks and their bars: Grind Veteran 100 of 500, Grind Legend 100 of 1,000, Perfectionist 1 of 100.
  - Seen on the iPhone 7 sideways, the Pro's small and bigger phones held sideways, and the Pro upright.
- **Shopping › Clothing:** PASS.
  - **The six flat pieces stand worn on the grey figure,** on the Pro upright and the Pro's bigger phone held sideways: Classic T-Shirt, Hartwell Work Shirt, Casual Hoodie, Classic Denim Jeans, Denim Jacket and Leather Jacket.
  - **The jeans stand in the plain shoes** (the figure's Shoe and Toe parts), upright and on the Pro.
  - **The four 3D pieces show as themselves:** the vest and the three runners.
  - **A fast flick up and down** left no blank card: each settled into its figure within 3 seconds.
  - **Not caught by QA:** the moment the flat picture gives way to the figure. Department 12 checked it afterwards, with its 2-second wait in (iPhone 7 sideways): three cards kept the flat picture and changed to the figure 2.01 s after each was made, with no script errors.
- **The purchase sheet on the bigger sideways phone:** PASS. At Confirm, the whole sheet (594×248 in the 750×381 view) shows, and Cancel and Confirm are both uncovered. At Purchase complete (594×279), Open Inventory and Done are both uncovered. On the iPhone 7's small sideways phone (163×177) both buttons are uncovered too.

**Both $700 pro tools (6.2):** PASS.
- **Refused with too little cash:** at $650 the button reads "Need $50 more" and the server refuses with the same words.
- **Refused below Level 11:** at Level 10 neither shows in Equipment, and the server refuses with "Reach level 11".
- **Bought:** with a double tap on Confirm, each was charged once: $2,440 → $1,740 → $1,040.
  - The Wallet has two "Equipment purchase" rows of −$700.
  - Both show "Owned"; "Coming soon" is gone.
  - Purchase complete lists the jobs each is now selected for.
- **Used:**
  - **The broom** on Floor Sweeping: "Using your Hartwell Pro Push Broom", Tier 2 in hand, Perfect, $45 + $9 tip.
  - **The picker** on Grounds Cleanup: "Using your Hartwell Pro Litter Picker", Tier 2, Perfect, $50 + $10 tip.
- **The Pro broom's grip:** each palm's distance from the handle's line, with the character standing still.

  | Body scale | Right palm | Left palm | Reach (right, left) |
  |---|---|---|---|
  | 0.8 | 0.25 studs | 0.19 studs | 85%, 93% |
  | 1.0 | 0.01 studs | 0.26 studs | 70%, 94% |
  | 1.25 | 0.02 studs | 0.37 studs | 70%, 94% |

  At 1.25 the hand is 0.87 studs wide, so 0.37 is within its half-width. Captures from the side show both hands on the handle. (0.57 and 0.47 studs, read just after a teleport mid-move, are not a standing pose.)
- **Not done:** the standard broom's grip, and the savings timed by QA (Gameplay's figures stand).

**Level 11's 21 jobs (6.1):** 18 finished, 3 not.
- **The pay and XP:** every finished job paid what Config/Jobs says.
- **The work barriers:** every work-area job had its 5 barriers up while it was worked, and none after.
- **The Wallet:** each job has its "Job:" and "Tip:" rows.
- **The timings below are QA's driver,** with the camera high above (58–61 fps). The driver marks every spot within reach at once, so on area jobs its times are a floor, not a player's.

| Job | Result | QA's work time | Gameplay's |
|---|---|---|---|
| TravelCenterShopSweep (Store and Lounge Sweep) | Perfect, $155 / 130 | 76.1 s | 77.1 s |
| TravelCenterLawn (Corner Lawn Mowing) | Perfect, $250 / 185 | 70.1 s | 113.6 s |
| ProduceApronWashNorth | Perfect, $220 / 150 | 43.6 s | 102.4 s |
| DieselLaneWashD1 | Perfect, $220 / 150 | 43.7 s | 107.8 s |
| JunctionApronWash (Truck Well Wash) | Perfect, $280 / 185 | 86.3 s | 135.9 s |
| JunctionTruckCourtCleanup | Perfect, $250 / 170 | 37.2 s | 115.5 s |
| SpaVacuumBayWash | Perfect, $250 / 185 | (49.1 s, not valid) | 114.0 s |
| MotorRowParcelRound | Perfect, $190 / 160 | (124.2 s, not valid) | 87.4 s |
| WestParcelRound | quality 85, no tip, $190 / 160 | (280.6 s, not valid) | 84.8 s |
| ProduceApronWashSouth, HarvestApronWashNorth, HarvestApronWashSouth | Perfect, $220 / 150 each | start, mark, finish | |
| SawyerApronWash | Perfect, $155 / 115 | start, mark, finish | |
| JunctionRearLaneCleanup, DieselLaneWashD2 | Perfect, $220 / 150 each | start, mark, finish | |
| TruckParkingCleanupA (West Half) | Perfect, $250 / 170 | start, mark, finish | |
| TruckParkingCleanupB (East Half), SpaPayLaneWash | Perfect, $190 / 135 each | start, mark, finish | |
| **SpaWindows** | **not finished by QA** | | 111.7 s |
| **TownHallPorticoWash** (to be timed once) | **not finished or timed by QA** | | 128.9 s (149.8 s once) |
| **TownHallDocuments** | **not finished by QA** (3 of 4 handed over) | | 91.6 s |

- **QA's method faults, found in this Play:**
  1. Prompts don't show or trigger while the camera is high above, so during the timed runs no door could be opened. The driver now drops back to the normal camera for each door.
  2. A run that timed out was only told to stop, and the next command woke its thread again. The three "not valid" times ran with an old run's thread still moving the character. The driver is now remade before each job.
  3. Long legs from indoors are walked, because the bike can't be called inside and the driver doesn't call it again once outside. Town Hall Documents' last hand-over (the T&L Academy, about 650 studs away) wasn't reached in the time.
- **What QA saw on the two window jobs, with Gameplay's answers:**
  - **The portico wash's step 2:** the east pane (x −106.8) has a boxwood hedge in front of it. The ground is clear only between the glass and the hedge (1.25 studs out at x −106.8, 2.5 at −104.2) or on the ramp 7 studs out. QA's marks were taken standing on the hedge. **Gameplay: real for a player.** Its own measured run stalled at 36 of 54 there and needed a hop into the planting bed by the ramp, (−106.0, 1.6, −468.3), 2.2 studs from the glass. After the publish, Executive Development chooses the fix: take the pane out of the step (a keepOut box in Config/Windows, then re-time the portico) or have World trim the boxwood.
  - **The portico wash's step 3 (the squeegee):** it took only 1 of 54 marks sent all at once. **Gameplay: QA's driver, not the job.** No order is needed. The server ignores a message of more than 40 marks whole, takes marks only within 11.4 studs (flat) of the character, and caps a step's total at 9 × its seconds plus 12. At a player's pace of about 6 a second, every mark goes in.
  - **Spa Windows:** the panes of the detail studio's DetailDoor3 (x 638.2), marked from the open front walk outside, took only 2 of about 50. **Gameplay: the same rate limit.** Those doors are the studio's west front and are worked from outside: its two runs cleared all 171 marks of each step from the front walk, at about x 637.
  - So the portico's east pane is the one real finding; Spa Windows and the squeegee are not faults.
- **For Gameplay to weigh:** the server accepts every spot within the tool's reach in one send. A changed client could finish the area jobs in 37–86 s against the 100–136 s measured. Movement validation before launch (Server Authority is off) is the place for it. **Gameplay agrees.** The allowance is a running total (Grid.fastEnough), so walking builds it up. Pressure washing allows 8 marks a second against the jet's 3.2, and 10.8 studs against 4.8. minSeconds is 45 on the 105-second aprons and 30 on the 120-second truck court. Its pre-launch proposal (a capped allowance, tighter limits, minimums at about 70% of each job's time) is in Executive Development's notes as gameplay-job-speed-limits-prelaunch-2026-12-24.md. Nothing is built.

**The tractor-trailer gaps:** nobody gets stuck. PASS.
- SleeperRig6 and SleeperRig2 each have a pocket between the cab and the trailer (z −645 to −640), floored by the chassis at height 3.6, with walls about 13.7 high on both sides.
- Dropped into either pocket, the character walks straight out sideways (9–10 studs, both ways) and is blocked only lengthwise.
- Beside Rig6 at (440, −633), it walks off three ways; only the trailer blocks it.
- The 5.2-stud gap between SleeperRig1 and SleeperRig2 wasn't stood in.

**The retired jobs:** PASS. Fresh Produce Order and Kitchen Ingredients are no longer jobs. Their routes are Level 12's Produce Round and Kitchen Supply Run, which aren't callable at Level 11, and neither showed in 40 offer samples.

**The simulator on main 6d54aba:** 16 of 18 pass; R3 and R12 fail. It doesn't block the save (Executive Development). See CALL_SELECTION_SIMULATION.md and call-sim/RESULTS_6D54ABA.md.

**Not covered:**
- Spa Windows, the portico wash and Town Hall Documents (above).
- The broom savings timed by QA, and the standard broom's grip.
- 6.4, the worn clothes: Fashion's OwnClothes is in this Studio, but QA didn't get to it.
- 6.5: two clients and true frame rates.
- Home on the Pro's small sideways phone: not by QA. Department 12 looked at it on 2026-12-23 (the plan fits at full width with the list below), without tapping every number.
- A real phone (QA and Department 12), once this reaches Test.

## 19. QA's one round for Levels 11 and 12 (Studio = main b4e3443): Level 11 PASS with two notes; Level 12 PASS but for one fix in Car-Trunk Orders

Two Plays only: nothing saved, not reverted to the last save, nothing changed in Edit. The Edit digest was 211 / 13958 / 2562993583 before and after, no probe is left, the device emulator is stopped and the quality levels were only read (Level01, Level21, QualityLevel10). Before the Play: 535 tests pass, selene 0 errors, all 213 scripts in Studio equal main. Every Studio Play is a blank save, so probes set it up as a real player: every customer met, the Cruiser with its basket and panniers, the Pro tools bought with test cash (never Robux), a blocky body at the largest scales with seven stand-in accessories where a fit was checked. Checklist: QA_CHECKLISTS_LEVEL11_AND_PHONE sections 8 and 7. Two players at once is not covered (7.5).

**The garden beds:** 252 realistic flowers and 0 blocks at 0, 5 and 16 s in both Plays (192 Maplewood and others, 60 at Willow Crescent), and still 252 / 0 after both yard jobs. PASS.

### 19.1 Level 11 (section 8)

- **The Commercial Pressure Washer:** PASS.
  - At Level 10 the server refuses it ("Reach level 11"); at Level 11 it's bought for $1,200 with one Wallet row.
  - Buying the Pro afterwards keeps the Commercial in use. The Standard, Pro and Commercial can each be chosen, and the choice holds over a respawn.
  - Forecourt Pressure Wash pays $95 + $19, 80 XP with the Pro (21.9 s) and the Commercial (16.2 s).
  - **Its picture on first showing:** in full colour (blue cart and surface cleaner) on the iPhone 7 sideways (Play 1) and the iPhone 17 Pro sideways (Play 2, a fresh Play: a ViewportFrame of 7 parts the moment the card came on screen). Upright on both phones: not reached.
- **The six pay cuts:** PASS. Each card's pay is the config's, and each pays it with the 20% tip and a job row and a tip row in the Wallet: Sawyer's forecourt leaves $65 + $13 (65 XP), Produce Forecourt Wash $125 + $25 (100), Forecourt Pressure Wash $95 + $19 (80), Frontage Leaf Clearing $65 + $13 (65), the side strip's leaves $65 + $13 (65), Town Hall's forecourt leaves $30 + $6 (45).
- **Produce Forecourt Wash's finish:** PASS. 0.0 s from the last mark to the reward (0.9 s with the Commercial): nonstop work doesn't wait for the lowered minimum, by design.
- **Spa Windows, the portico wash and Town Hall Documents:** PASS. Spa Windows $220 + $44, 165 XP at 100% (162 s walked); the portico $155 + $31, 130 XP (both panes); Town Hall Documents $190 + $38, 160 XP, all four hand-overs (the Community Center's lobby twice, Town Hall's reception, the Academy's counter).
- **The Dry Goods Run:** PASS. $315 + $63, 225 XP; the card reads "Step 1 of 5 · Deliver to Maple Market's counter", then "Full tip: 4:25 left" and later "Full tip missed · smaller tip: 1:53 left". **Note for Department 12:** the toast "Step outside to get your bike" sits over the card's title line.
- **The Pro Litter Picker:** PASS. Bought for $700 (one Wallet row); in use on the five trash jobs and the two cleaning jobs (reach 3.2); Staging Sweep $220 + $44 and the cross-aisle sweep $280 + $56.
- **The guide's dots:** PASS on nine Level 11 jobs. Only the ring, the pin and dots (no beam, no other part), the shown dots 3.0–3.9 apart and reaching the target. One 5.2 gap at Exterior Detail, at the step up to the car; the capture shows dots to the car.
- **The moved furniture** (Residential bb985c5, the widest body):
  - **Townhome 1's WC basin: marginal.** The body stops at lx 10.93–11.22 beside the toilet's front, its front about 1.2–1.5 studs from the basin's face (before the move it got no closer than 3.2). Placed in the lane, it stands 0.5 from the basin; walked, it gets only partly in. For Residential and Interior Design.
  - **A2's wardrobe and the chest–bed gap:** PASS (in front of the wardrobe's right half, 0.95 from its face; past the chest to beside the bed, twice).
- **The landing camera** (iPhone 7 sideways, default zoom): still one in-and-out jump each, against two before: Block A's storey-2 landing (biggest one-frame move 10.2) and house 1's half-landing (9.9). For Residential and Gameplay (a closer camera limit).

**Level 11 passes.** The two notes (the WC basin and the landing camera) don't stop it.

### 19.2 Level 12 (section 7)

Every one of the eight rang from the server naming the work, was accepted, and was worked to the reward at 100%. Each paid the framework's price plus the 20% tip, with a job row and a tip row in the Wallet. Times are with QA's teleport helper, so they are not a player's times.

| Job | Pay + tip, XP | The job's area held |
|---|---|---|
| Plant Sweep and Windows (Mrs. Chen) | $190 + $38, 150 | not read |
| Hall Sweep and Windows (Ms. Vasquez) | $155 + $31, 130 | isFree false; her Linen Round and Linen Delivery true |
| Warehouse Sweep and Windows (Ms. Parker) | $155 + $31, 130 | isFree false; her Event Setup and Tear-Down true |
| Kitchen Sweep and Windows (Ms. Moretti) | $155 + $31, 130 | — |
| Yard Care: 1 Willow Crescent (Mrs. Chen) | $190 + $38, 150 | — |
| Yard Care: 2 Willow Crescent (Ms. Vasquez) | $155 + $31, 130 | — |
| Truck Stop Cleaning (Mr. Dawson) | $190 + $38, 150 | isFree false; the forecourt, windows, lawn and parking jobs true |
| Car-Trunk Orders (Mr. Ortiz) | $155 + $31, 130 | — |

- **The four inside jobs:** PASS.
  - Each Travel goes through its `WorkEntrance`: Star Laundry (-253.5, -477), Brightwater (-255, -603), Lakeside (-266, -729), The Copper Spoon (-504, -677).
  - **Panes: 6, 5, 9 and 9**, exactly the plan's. Every pane was cleaned from the ground in front of it.
  - **The sweep marks** (104, 89, 45 and 50) all lie on the floors and the painted aisles under the roof: none on a machine, table, cart or forklift, none outside.
  - **The Copper Spoon's top row:** its 128 marks run y 2.8–12.5 and all were cleaned, so the tall window can be finished. The glass of the floor above (y 17.6 and the dormers) has no marks.
  - **Free broom and Pro Push Broom:** both worked Brightwater's floor (18 s and 16 s with the helper, which doesn't show the saving).
  - **Note for World:** walking Lakeside's windows, the character climbed onto the awning ledge over them (y 12.2). From there the marks are out of the pole's reach, so a player who gets up there must step down.
  - Not checked: Brightwater's floor reaching the van door.
- **The two yards:** PASS.
  - "No gear" on the call; each step brings its tool.
  - **Mowing marks: 286 at number 1 and 187 at number 2** (the plan said about 293 and 197). Every one is on the lawn (the `Lawn` part), none on a bed, the walk, the drive or the street.
  - Weeds 10, leaves 12, plants 20 and water 20, all on the beds.
  - **House 2's pine:** the lowest thing over any mowing mark is 6.0 studs above the grass, so the mower passes under it.
  - **The Wide-Deck Mower and the Pro Gardening Kit:** the mowing step took 29 s and 19 s against 49 s and 32 s with the standard mower (with the helper).
- **Truck Stop Cleaning:** PASS, with the camera note below.
  - **The paper:** 12 pieces, 6 in the men's restroom and 6 in the women's, picked up with the trash bag and again with the Pro Litter Picker.
  - **The scrub:** 84 marks on the fixtures (the toilets and sinks were not counted one by one).
  - **The sweep:** 60 marks, 40 in the store and 20 in the lounge, with the broom and with the Pro Push Broom.
  - **The signs:** the "Wet floor" sign is there only during the job and gone after, both times. There is no "Out of order" sign, stink cloud or plunger (they wait for Julie's yes).
  - **The four paper holders** stand at (536.40, 2.8, -636.9), (541.82), (548.18) and (553.60).
  - **The largest body in the stalls:** it walks into all four stalls with the door open, turns round and walks out. The doors close by themselves after about 10 s, even with someone inside. From inside, the door's Open prompt works once the camera faces the door. In the narrow stalls the camera sits in the head until the player turns it to the door. No door shuts a player in.
- **Car-Trunk Orders: one fix needed.**
  - **The card:** "Box 1 of 8 · Load it into the blue sedan", then "Box 2 of 8 · Pick it up at the order counter", and so on to Box 8. The cars come in a new order each run, and the card's car always matched the stop's car (0 mismatches over 16 stops).
  - Eight boxes for five cars: two each for the green SUV, the black SUV and the blue sedan, and one each for the white and red sedans.
  - **The cars:** the five stand at z -478.5 to -514.5 inside the lot (x -571.9 to -556.1), anchored, with all wheels on the ground (Lot at y 0.2). Each car's `LoadAt` and `TrunkAt` are at its trunk. The accessible stall at -469.5 is empty. The captures show the green, red and blue cars told apart; the white and black ones weren't captured.
  - **FAIL: a box goes into the neighbouring car.** A car two stalls away doesn't take the box. But standing at the next car's loading spot (9.0 studs along the row), the box for the car beside it is taken, three times out of three. The reach for a drop is the step's 3.2 plus the server's slack of 6 (JobService `REACH_SLACK`), 9.2 in all, and the cars are 9 apart. **For Gameplay:** a smaller slack for the trunk orders, below 9 (for example 3.2 + 1.5), would make a wrong car refuse the box.
  - Not counted as a delivery: its route isn't "Delivery". In the 70 calls of the check below, deliveries were 13 (19%, under the 1 in 3).
  - The box fading at the back of the car: not watched.
- **The phones** (iPhone 7 and iPhone 17 Pro, sideways and upright):
  - **The Car-Trunk card,** "Box 2 of 8 · Load it into the red sedan", fits on all four (every line fits its box, 9 pt).
  - **Note for Department 12:** upright, on both phones, the card lies over the cash and level pills at the top left. For testers, Drive test and Test saves cover its right side and Quit (players don't see those two buttons).
  - **The incoming call** for Yard Care on the Pro sideways: Mrs. Chen's portrait, "$190", "150 XP · 90 s · No gear", nothing covered. The other seven call screens were not captured.
  - **The job pictures:** the eight have no pictures of their own in the code; the Wallet draws each job's main skill's picture (Cleaning for the six cleaning jobs, Landscaping for the yards, Logistics for the trunk orders), and all three exist.
- **The settled list in play (7.3):** PASS.
  - **At Level 12, 70 rung calls:** none of Store and Lounge Sweep, West Lot Cleanup, the six deliveries or the ten retired halves. The live offers hold 64 jobs, as planned, the eight new ones among them.
  - **Still on offer:** Mr. Hayes's Forecourt Leaf Clearing, Mr. Ortiz's Warehouse Front Windows and Mrs. Bennett's Forecourt Leaf Clearing rang. Mr. Hayes's Office Windows is on offer but didn't ring in the 70.
  - **Maplewood's Levels 7 to 10:** pressure washing, fence painting, mowing and house cleaning all rang.
  - **At Level 11, 80 rung calls:** Store and Lounge Sweep rang twice, and no Level 12 job rang. West Lot Cleanup is on offer (65 jobs) but didn't ring in the 80 (about a 1 in 65 chance a call).
  - **West Lot Cleanup with the cars parked** (rung directly): 78 pieces, none under a car. Its guide leads to (-554.0, 0.8, -503.0). It pays $155 + $31 (Gameplay's price for 75 s; 115 XP in the config).
- **An old save at Level 12 (7.4):** PASS, made as the plan says Studio allows.
  - **How it was done:** API access is off, so the game's own load path can't be re-run without rejoining. A server probe rewrote the live save as the old one. It had XP 1,234 into Level 12, by-job tool choices in the old format (Pro Push Broom on one job and Standard Broom on the retired sweep, the picker, Commercial and Pro washers, Wide-Deck Mower and Pro kit), and Mr. Dawson's last job the retired Store and Lounge Sweep and Mr. Hayes's the moved Parcel Round. The probe then ran the load's own steps in its order (Migrations.run, then the inventory's load-time settle).
  - **The level, XP and Wallet are exactly as written:** Level 12, 1,234 into it, the same cash and the same newest Wallet row. Version 6.
  - **One setting per tool:** each tool slot holds the best tool chosen on any job (Pro Push Broom, Pro Litter Picker, Commercial washer, Wide-Deck Mower, Pro kit). No by-job choice is left. A Truck Stop Cleaning afterwards used them and paid $190 + $38.
  - **The old jobs in the history** stay as written. Both job ids are still in the config, so the phone has a name for each.
  - **The retired and moved runs:** a run in progress isn't kept in the save (JobService writes nothing of a run to it; a run ends with the visit), so there is none to restore.
  - **For this player:** the eight new jobs are on offer and none of the stopped ones.
  - **The attributes:** about 257 bytes, the longest string 8 characters. No new warning in the log (only the usual Studio DataStore refusals and an avatar's joint note).

**Level 12 passes but for one fix:** Car-Trunk Orders lets the neighbouring car take a box, 9.0 studs against a reach of 9.2 (for Gameplay). Not reached in this round: the washer's picture upright on both phones, seven of the eight call screens, the box fading at the trunk, and Brightwater's floor at the van door.

## 20. QA's Level 13 sign-off (Studio = main f519a33's src, `Levels.LEVEL_13` on for the Play only): PASS but for two jobs held back and the Travel Center's stall

Three Plays: the first for 20.1 to 20.7, two more for Executive Development's list (20.8). For each Play with the switch on, `Levels.LEVEL_13` was switched on in Studio and set back right after the Play started; Levels is 5220 / 3430580349 again, all 217 scripts equal f519a33's (2194851905) before and after, nothing saved, not reverted to the last save, no probe left in Edit. Checklist: QA_CHECKLISTS_LEVEL11_AND_PHONE section 9. As in 19, the blank Studio save was set up as a real player by probe: Level 12, every customer met, the Cruiser with its basket and panniers fitted, 3 stars, the older jobs and rounds in its history, test cash (never Robux). Job times are with QA's teleport helper, so they are not a player's times.

**The garden beds:** 252 realistic flowers and 0 blocks at 22, 24 and 27 s of game time. PASS.

### 20.1 In code

- **Tests:** 555 pass and selene has 0 errors, on main 054432f (the newer main, below).
- **The call check** (`tools/call-sim/run -- --level 13 --level13`, QA's new switch for the simulator; the files don't change): see 20.5.
- **The ladder:** with the switch on, Level 13 is the top level and 12 to 13 takes 4,000 XP. PASS.

### 20.2 The 34 new jobs, each once to the reward: PASS

Every one rang from the server naming the work, was accepted, went through its `WorkEntrance` where it has one, was worked to the reward at 100%, and paid the config's price plus the 20% tip, with a job row and a tip row in the Wallet. While each ran, every older job it takes the place of was held (`isFree` false at each of their sites).

| Job | Pay + tip, XP | Marks a step | Older jobs held |
|---|---|---|---|
| Harvest inside (Mrs. Becker) | $375 + $75, 265 | 122 / 102 / 80 / 80 / 116 | all 3 |
| Produce inside (Mr. Ortiz) | $405 + $81, 280 | 137 / 161 / 161 / 78 | both |
| Junction inside (Mr. Hayes): held back, see 20.8 | $280 + $56, 205 | 111 / 68 / 68 / 190 | all 3 |
| Sawyer inside (Mr. Sawyer) | $315 + $63, 225 | 135 / 151 / 217 | all 3 |
| Travel Center inside (Mr. Dawson): held back, see 20.8 | $440 + $88, 300 | 12 / 84 / 60 / 251 / 251 | both |
| Auto Spa inside (Mr. Delgado) | $250 + $50, 185 | 40 / 171 / 171 / 44 | Spa Windows |
| Star Laundry inside (Mrs. Chen) | $250 + $50, 185 | 104 / 104 / 104 / 109 | her sweep |
| Brightwater inside (Ms. Vasquez) | $250 + $50, 185 | 89 / 119 / 119 / 132 | her sweep |
| Lakeside inside (Ms. Parker) | $280 + $56, 205 | 45 / 128 / 128 / 150 | her sweep |
| Copper Spoon inside (Ms. Moretti) | $250 + $50, 185 | 50 / 128 / 128 / 109 | her sweep |
| Harvest grounds | $440 + $88, 300 | 116 / 589 | all 3 |
| Produce grounds | $190 + $38, 150 | 136 / 180 | both |
| Junction grounds | $345 + $69, 245 | 67 / 449 | both |
| Sawyer grounds | $375 + $75, 265 | 191 / 491 | all 3 |
| Travel Center grounds | $315 + $63, 225 | 122 / 187 / 148 | both |
| Star Laundry grounds | $375 + $75, 265 | 308 / 450 | new work |
| Brightwater grounds | $345 + $69, 245 | 80 / 450 | new work |
| Lakeside grounds | $405 + $81, 280 | 330 / 363 | new work |
| Copper Spoon grounds | $220 + $44, 165 | 51 / 263 | new work |
| Town Hall inside (Mrs. Bennett) | $190 + $38, 150 | 123 / 36 / 36 / 129 | her sweep |
| Town Hall grounds | $220 + $44, 165 | 63 / 183 | both |
| Yard and Driveway, 1 Willow Crescent | $220 + $44, 165 | 286 / 10 / 12 / 20 / 20 / 77 | Yard Care 1 |
| Yard and Driveway, 2 Willow Crescent | $190 + $38, 150 | 187 / 10 / 12 / 20 / 20 / 72 | Yard Care 2 |
| Commercial Motors (Mr. Turner) | $190 + $38, 150 | 11 / 173 / 173 / 57 | new work |
| Collision & Recovery (Ms. Jensen) | $155 + $31, 130 | 29 / 84 / 84 / 89 | new work |
| Auto Service (Mr. Ellis) | $155 + $31, 130 | 40 / 50 / 50 / 109 | new work |
| Economy Motors (Ms. Young) | $155 + $31, 130 | 32 / 138 / 138 / 47 | new work |
| Premier (Mr. Quinn) | $155 + $31, 130 | 133 / 35 / 117 | new work |
| Academy (Mrs. Ingram) | $155 + $31, 130 | 75 / 83 / 83 / 78 | new work |
| Event Lawn: Southwest (Ms. Tran) | $155 + $31, 130 | 544 / 59 | new work |
| Event Lawn: Southeast (Ms. Tran) | $155 + $31, 130 | 544 / 59 | new work |
| South Green (Ms. Tran) | $190 + $38, 150 | 367 / 109 | new work |
| Accessible Parking Painting, Sawyer Lumber | $155 + $31, 130 | 154 / 16 / 26 | new work |
| Accessible Parking Painting, the Academy (twice) | $155 + $31, 130 | 154 / 16 / 24 | new work |

- **The ways in:** the six new ones led in: Commercial Motors (614, -724), Collision & Recovery (319, -699), Auto Service (245, -693), Economy Motors (348, -572), Premier (274, -552), the Academy (-646, -855). Junction's (-269, -799), Town Hall's (-142, -469) and the Level 11 and 12 businesses' too.
- **What the marks lie on** (read on the last 13 jobs, by what is under each mark):
  - the dealers' and Academy's floors: their sales floors, carpets and concrete, nothing else;
  - their windows: on glass, with a few on the mullions;
  - their lots: on asphalt and the painted stalls;
  - Ms. Tran's lawns: all 544, 544 and 366 on the lawn (one on a tree trunk at South Green), and the litter on the gravel and the lake path;
  - the paint: the blue on the two stalls, the symbols on the wheelchair figures, the stripes on the stripes.
- **Five of Commercial Motors' 173 window marks** have a vehicle's body within 1.5 studs of the glass. They were still cleaned; QA didn't look at where that vehicle stands.
- **The closed areas** came up on their own step and were gone after:
  - the dock aprons at Harvest, Sawyer, Star Laundry, Brightwater and Lakeside, the Copper Spoon's van court, Junction's truck well and truck court, and the Travel Center's truck parking;
  - both painting jobs, on all three steps.
  - Nothing closed on the other inside jobs or the lawns.
- **The painting jobs:** they start with the worn, grey patches on the blue, the symbols and the stripes, and with cones, tape and the "Workers present" sign round the two spaces (captured at the Academy). Julie has approved the roller since (6bf4037).
- **The two $800 kits:** in use on every window job and the Showroom Detail (`WindowTools` = Commercial Window Kit, `CarCare` = Commercial Car Wash Kit). The Showroom Detail cleans 4 cars, 68 marks a coat, and pays $250 + $50. The time each kit saves is in 20.8.

### 20.3 What else opens at Level 13: PASS

- **The two kits:**
  - At Level 12 both are refused ("Reach level 13").
  - At Level 13 both are bought for $800, with one Wallet row each, and Shopping › Equipment shows them as Owned.
- **The Road Bike:** at Level 13 the server refuses it ("Not for sale yet"), and Shopping › Vehicles shows only the Cruiser, the basket, the panniers and the delivery kit. This was f519a33. Since then main has put the bike on sale with the switch (c53d2b9), so see 20.6.
- **The level-up card** (Level 12 to 13): "Level 13", Equipment with the two kits and their prices, and no jobs. It is sent once, and again only after the phone asks again.
- **Mrs. Ingram and Ms. Tran:**
  - **Introductions:** they come as before, from another customer, with a directions button: Mrs. Bennett's about Ms. Tran, Mr. Sawyer's about Mrs. Ingram. Shown in Messages.
  - **Portraits:** both have one.
  - **The phone's count of customers** takes them in once the top level is 13.
  - **Before they're met:** the Academy's two jobs aren't on offer. Ms. Tran's are on offer, because her introduction had already come.
- **The six deliveries moved up:** all six rang in the 80-call check (20.5), and are on offer with the basket and panniers fitted.

### 20.4 An old save at Level 12 moving on: PASS

- **2,500 XP past the start of Level 12:** still Level 12, "Level 12 · 2500/4000 XP" on the HUD, and no card.
- **5,000 XP past it:** Level 13 at once, 1,000 past its start. The HUD reads "Level 13 · MAX".
- **The card:** within one check (about 8 s), once, as in 20.3.
- **Nothing else moves:** Level 13 adds no save version (Migrations is still 6), so the tools, the Wallet and the history are unchanged. The level comes from the total XP, as the plan says.

### 20.5 The call rules at Level 13

- **In play: PASS.**
  - CallService offers **67 jobs**, as planned.
  - None of the 35 older jobs is offered. Fence Painting and Grounds Mowing are below the five-level window.
  - In 80 rung calls (declined), none of the 35 older jobs rang, nor Store and Lounge Sweep, West Lot Cleanup, Fence Painting or Grounds Mowing.
  - 66 of the 80 calls were Westbridge's (83%), 50 different jobs rang, and deliveries and rounds were 12 of 80.
  - Maplewood's Pressure Washing rang 10 times: a small sample, and the simulator's balance rule (R11) passes.
- **The simulator** (1,000 calls a profile, 2,000 sessions; R2, R5 and R6 measured against Level 13's 85%):
  - R1 to R11 pass.
  - Westbridge's share is 84% (P1) to 87% (P5), and 86% with no bike or no cargo (R2, R6).
  - Maplewood keeps 13% at the least, and every Maplewood job that can ring rings (R5).
  - Every Westbridge job type rings, the fewest 10 times: Motor Row Parcel Round in P6 (R1).
  - Everyone new is met by 4 minutes (R9).
  - **R12 misses at Level 13:** the five dealers' customers call in 81–83% of fifty-call sessions, against the 9 in 10 that Level 12 meets. The lowest: S1 Ms. Young 81.2%, S5 Mr. Turner 81.5%. With 67 jobs a session holds about 40 different ones, so a customer with one or two jobs is missed about 1 session in 5. **For Gameplay and Julie:** keep the 9 in 10 at Level 13, or set a Level 13 figure.

### 20.6 On main since this Play (not in Studio, not tested)

Three changes reached main during the round:
- **The Road Bike on sale with Level 13's switch,** and the basket for either bicycle (c53d2b9, 9ca0cbd; Items, ShopApps).
- **Junction's office windows** close a strip of the courier lane (0752d65; WorkBarriers, WorkZone, WorkZoneService).
- **The Travel Center's restrooms:** one open stall each (4f331a1, ab70d73; the build script, not src).

What each needs, in a short QA Play once it is in Studio:
- **The Road Bike:** its on-sale switch as main has it. The bike itself was played in 20.8, made on sale in the Play's memory.
- **Junction's inside job:** its window step's closed strip.
- **The Travel Center's inside job:** its paper and scrub steps in the new restrooms, and the largest body in the open stalls.

### 20.7 Not covered

Two players at once; a real phone (after Test); a player's own times with each kit.

### 20.8 The second round: Executive Development's list (two more Plays, same Studio)

**Held back, at Executive Development's word:** Truck Stop Cleaning, Level 13's Travel Center inside job, Junction's Office Windows and Level 13's Junction inside job. Julie found faults in these live jobs today, and their fixes go in with Gameplay's turn after this one. They are tested again then.

**1. Reaching 13: PASS.**
- 12 to 13 takes 4,000 XP.
- Saved-up XP counts as normal: 2,500 past keeps Level 12, and 5,000 past makes 13 (20.4).
- Nobody drops a level: the switch only adds the 12-to-13 step (Config/Levels), so Levels 1 to 12 keep their XP.
- The card shows no jobs.

**2. The jobs: PASS, but for the two held back.**
- **The list:** 67 on offer at Level 13 in both Plays with the switch on. Westbridge is about 85% of calls (83% in play, 84–87% in the simulator).
- **Every new kind, played to the reward (20.2):**
  - both painting jobs, with the standard roller and with the Pro Paintbrush's wider one;
  - the four-car Showroom Detail;
  - the Auto Spa's inside job;
  - Mrs. Bennett's Town Hall inside job.
- **Pay and XP:** as LEVEL_13_PLAN.
- **Missed calls block nobody.** Ms. Tran's South Green and Mr. Turner's Commercial Motors calls were left to ring out (12 s). Both went to Recent calls. South Green rang again at once. Afterwards both jobs were still callable and on offer, among the 67.

**3. The kits: PASS, but the rejoin can't be shown in Studio.**
- **Before 13:** at Level 12, both kits are refused ("Reach level 13"). With the switch off they're "Not for sale yet" at any level, and Shopping › Equipment lists 12 products without them.
- **Buying:** at 13 each costs $800, with one Wallet row (20.3).
- **Their on/off:** the Inventory's choice (`SelectItem`) turns each one off and on. The job's tool follows it.
- **The time they save:**

| Job | Kit off | Kit on |
|---|---|---|
| Economy Motors, the two window steps | 7 s and 7 s, 328 refusals | 4 s and 4 s, 77 refusals |
| The four-car Showroom Detail | 19.7 s | 14.3 s |

  These are QA's helper's times, not a player's.
- **A rejoin:** Studio keeps no save (API access is off), so it can't be shown.

**4. The Road Bike: PASS** (made on sale in the Play's memory only; Config/Items in Studio still has it hidden).
- **Buying:** bought at Level 13 for $2,000; a second buy is refused as owned.
- **Speed:** WalkSpeed 29 on it, against the Cruiser's 26, and both reached their top speed riding.
- **Its cargo:** the basket and the panniers fit on it.
- **A delivery:** a Parcel Round on it was delivered, 3 stops, and paid $155 + $31, 140 XP.
- **Packages on it:** with the packages on, riding the Cruiser and putting the bike away both say "Deliver your packages first".
  - Bringing the Cruiser said "No room here" at that spot, before the packages are checked.
  - Getting off where there's no room sends the bike to the Garage, with the packages in hand. Then the Cruiser can be ridden with them. That's carrying them, not a switch.
- **Parking:** getting off on open ground parks the Cruiser upright beside the player, on the ground.

**5. This week's changes**
- **Tools: PASS.**
  - **In the hand:** on three jobs (Harvest's grounds, the Auto Spa's inside job and the Academy's painting) the tool stayed in the right hand on every frame, through walking and a jump across the site.
  - **Afterwards:** it's gone after each job ends, and no job tool is left in the world.
- **The lowered vehicles: PASS.**
  - **Collision & Recovery's frame bench car:** all four tyres on its deck (1.20 on 1.20).
  - **The vans:** the Copper Spoon's catering van, the Academy's two vans and Lakeside's van stand with their wheels' bottoms on the ground.
  - **The Copper Spoon's court wash** (Terrace and Van Court, $220 + $44): finished, 263 wash marks, none under the van, 10 within 1.5 studs of it.
- **The two offices (Lakewalk Realty and office B): PASS.**
  - **The doors:** all 22 stand open and were walked through both ways, the two store doors along their own axis.
  - **The stairs:** each walked up to the upper hall and back down, about 5.5 s each way. The lowest clear height over a tread is 11.7.
  - **The upper rooms:** entered through their doors.
  - **The body used:** the Studio avatar, 3.55 wide with its accessories, 2.03 deep and 6.88 tall.
- **Houses 2 and 3's stair camera: PASS, with one note.**
  - **The walk:** from the hall to the landing and back, with the camera at 12.4.
  - **On the stair:** the camera comes in to 5 or closer.
  - **Back in the hall:** facing the open hall, it's 12.4 again. Facing the stair it stays near 5, because the stair is behind the player.
  - **The note:** the biggest frame-to-frame jump was 3.8 at house 2 (two over 3) and 2.4 at house 3. Residential's own walk saw 1.7. QA's scripted walk turns more sharply than a player.
- **Townhome 1's moved basin: PASS** (a stand-in block on Residential's spot, 11.8–13.0 by 17.9–18.9; the toilet at 10.7–14.1 by 20.1–22.1; Play only, removed).
  - **Walking in from the hall:** the body slides along the basin and comes to rest beside it. Its front ends 0.3 past the basin's face (less than the 0.5).
  - **The toilet:** the body stands in front of it.
  - **Getting out:** it turns and walks out to the hall.

**6. Levels 1 to 12 with the switch off: PASS.**
- **What's off:** MAX_LEVEL is 12, and there's no 12-to-13 step.
- **The jobs:** at Levels 5, 11 and 12, none of the 40 jobs marked Level 13 is callable or offered, and Ms. Tran and Mrs. Ingram offer nothing.
- **The shop:** both kits and the Road Bike are "Not for sale yet".
- **The screen:** the HUD reads "Level 12 · MAX". Nothing on screen names Level 13, the kits, the Road Bike, Ms. Tran or Mrs. Ingram, in Shopping › Equipment, › Vehicles or anywhere else.

**The kinds of trouble Julie found, looked for elsewhere**
- **A door shutting on someone:** the offices' 22 doors stand open and never shut. The Travel Center's stall doors do, below. QA didn't look at other jobs' doors this round.
- **Rooms too small:** the offices and the townhome's WC take the 3.55-wide body.
- **A first step that isn't where the guide leads:** not seen in this round's jobs. Gameplay is changing Vacuum Bays Wash and the corner lawn to start at the leaves.
- **The men's restroom ceiling, reproduced** (the old layout, still in Studio):
  - **The door:** the stall door opens only from its prompt and shuts by itself about 10 s later. It pushed a player standing in its swing about 1 stud.
  - **The toilet:** walking at it steps the body up onto it.
  - **A jump in the stall:** it lifts the head top to 12.8–13.0, against the ceiling at 11.8; the stall top is 7.2.
  - **Over the stall:** in two of three jumps the player came down outside the stall, over its front or the partition.
  - **To check on the new layout:** nobody can get up onto the stall, jumping included.

**Level 13 passes** on f519a33 for every job but the four held back, the kits, the Road Bike, the card, the introductions, an old save moving on, the list in play and the switch off. What's left before the switch goes on:
- **Must be seen first:**
  - Gameplay's fixes in Studio and QA's second play of the Travel Center's and Junction's jobs: the new restrooms with nobody getting up onto the stall, and Junction's panes;
  - the short Play for the changes in 20.6.
- **To decide:** R12 at Level 13 (Gameplay and Julie).
- **Needs a real phone or two players:** a rejoin with the kits and the Road Bike kept; two players at once; the phone's screens on a real phone.
- **Last:** Julie's yes.

## 21. QA's last Level 13 round (Studio = main be6ee58, 220 scripts, digest 399896149; `Levels.LEVEL_13` on for Play B only): Level 13 PASS; the ceiling fix FAILS for tall bodies on furniture; the phone bar not tested

Two Plays, nothing saved, not reverted. Play A had the switch off at Level 12 (Level 11 for Junction's windows). Play B had it on at Level 13. After the Plays, Edit was checked: Levels 5220 / 3430580349 with the switch off, Studio = disk, and no QA or GP_ object left. The jobs were played with QA's helper, which teleports to each mark, so the times below are not a player's times.

### 21.1 The jobs, paid as configured (all at 100% quality)

| Job | Play | Marks per step | Guide's end to step 1's nearest mark | Pay / XP paid | Config |
|---|---|---|---|---|---|
| TruckStopCleaning (Restroom and Store Cleaning) | A, L12 | 26 / 82 / 73 / 59 (four steps: sweep, restroom paper, toilets-sinks-mirrors, coffee bar and checkout) | 1.2 | $190 / 150 | 190 / 150 |
| JunctionOfficeWindows | A, L11 | 182 / 182 | 2.5 | $155 / 130 | 155 / 130 |
| JunctionOfficeWindows | B, L13 | | | $155 / 130 | |
| SpaVacuumBayWash | A and B | 36 / 247 | 1.4 | $190 / 150 | 190 / 150 |
| TravelCenterLawn | A and B | 169 / 307 | 1.4 | $250 / 185 | 250 / 185 |
| TravelCenterShopSweep | A | 59 / 147 | 1.2 | $155 / 130 | 155 / 130 |
| TravelCenterInside | B, L13 | 26 / 82 / 73 / 58 / 251 / 251 | 0.7 | $470 / 320 | 470 / 320 |
| JunctionInside | B, L13 | 111 / 182 / 182 / 190 | 2.4 | $375 / 265 | 375 / 265 |

The Wallet showed each job and its tip. For every job, the guide's last point was the closest of all its points to the first step's marks.

### 21.2 The Road Bike as main has it: PASS

- **At 12:** Shopping's Vehicles page has the Cruiser ($300), the basket and the panniers, but no Road Bike. The basket reads "Needs the Cruiser Bicycle".
- **At 13:** the Road Bike is on the page at $2,000, and the basket reads "Needs either bicycle". It was bought through the real buttons (card, Buy, Confirm). The Wallet shows "Vehicle Purchase: Spoke & Pedal Road Bike −2000". Ride works.
- **The Cruiser at 12:** bought the same way; rides.

### 21.3 The restrooms (Play A): PASS but for one door note

- **Bodies:** "tallest" is BodyHeight 1.05, BodyType 1, Proportion 0 (head top 6.8 above the feet). "Widest" is BodyHeight 1.05, BodyType 1, Proportion 1 (bounding box 3.9 wide, head top 6.2). The widest body went in the men's restroom and the tallest in the women's; the two rooms are mirror images with the same parts at the same heights. Each walked at the toilet, sinks, partition, stall front, door and dryer with jump held for 2.5 s, from the middle of the room and from inside the stall.
  - The head stayed under the 11.7 ceiling everywhere. The closest was the tallest body at the women's vanity, 0.10 under.
  - The camera stayed at least 1.1 under.
  - Nobody was stuck, and every walk back out worked.
- **The toilet:** nobody gets up onto a toilet or a stall. A player put on top of the toilet is pushed straight off by its full-height blocker. Jumping there while pushing at the partition, the body rose 0 studs.
- **The main door** (DoorService), opened with E:
  - It closes after 12 s whoever is in its swing. Players aren't among the people DoorwayService holds a door for.
  - A player standing in the swing on the store side was pushed 3.7 studs, through the doorway into the restroom.
  - A player standing on the threshold was pushed 0.7 studs.
  - Nobody was trapped; both walked on.
  - During the job the doors are held open with no prompt (keepOpen).
- **The door prompt** shows only when the door is on screen. That is how Roblox works, not a fault.

### 21.4 The ceilings: FAIL for tall bodies standing on furniture (affects players)

- **Cause:** home furniture is a MeshPart with box collision (`CollisionFidelity.Box`). Its walk-on top is its tallest point over the whole piece:
  - 2B's bed: 5.1 studs, the headboard;
  - a lounge chair: 4.8 (2B) or 4.1 (12 Oak Lane);
  - a sofa: 3.7 (back).
- **What a jump does:** HeadroomController keeps a jump under the ceiling. Holding jump at the 2B sofa still takes the body up onto the sofa's box and then onto the bed's box. From there, a body this tall goes through a 10-stud ceiling just by standing on it.
- **Standing still on the piece, measured:**
  - Maplewood Apts 2B (upstairs, 10.0 studs), on the bed, tallest body: head +1.12, hair +1.90, camera +3.24 through the ceiling. This lasts as long as they stand there. The capture shows the roof's underside and the head through the ceiling.
  - 2B, on the bed, default body: head +0.15, hair +0.98, camera under.
  - 2B, on the lounge chair, default body: head −0.13, hair +0.70.
  - 12 Oak Lane (10.0 studs), on the lounge chair, tallest body: head +0.82, hair +1.58, camera +0.06.
  - 12 Oak Lane, on the sofa or a side table: head under, hair +0.7.
- **Holding jump for 3 s, a tall body:**
  - 2B's sofa: head +1.15 for 2.0 s, camera +3.16 for 1.3 s (onto the bed).
  - 12 Oak Lane's and 7 Birch Court's lounge chairs: hair +1.57, head +0.79 for 0.5 s.
  - Other pieces: hair up to +0.9 on the sofas and side tables of 12 Oak Lane and 7 Birch Court. This is more than Gameplay's known 0.3 to 0.6.
  - Nobody got stuck. Walking off always worked.
- **Walking only, or one jump when blocked:** no part went through the ceiling (2B's sofa: head −3.5, camera −1.1).
- **Maplewood Apts 2A** (13.1 studs): nothing through.
- **A Westbridge office room** (11.0 studs, tallest body, jump held at 8 pieces): head under (worst −0.49), hair +0.47, camera +0.81 once for a moment.
- **Each job still finished at 100%:**
  - House Cleaning at 12 Oak Lane and 7 Birch Court: $300 / 120;
  - Apartment Cleaning in 2A and 2B: $175 / 75.
- **Outdoors, default body:**
  - jump 7.19 and 7.27 studs;
  - after getting off the Cruiser, 7.24 and 7.27;
  - a rider's JumpPower is 0, and the body rose 0.00 when jump was pressed;
  - riding during a job is refused ("Not while you're working").
- **Not checked:**
  - kerbs and steps (the one walk at a kerb didn't cross it);
  - the player's own home;
  - a phone's own auto-jump. A computer has none; held jump and one jump when blocked stood in for it.

### 21.5 Junction's closed strip: markers PASS; a vehicle coming up the lane NOT TESTED

During JunctionOfficeWindows, the work zone was up: cones, tape and the sign ("Workspace.WorkZones.Junction Freight & Parcel forecourt"). In 60 s nothing moved in the courier lane, x −230 to −200 and z −860 to −760. The working player can't ride ("Not while you're working"). So a vehicle meeting the strip needs a second player, or a van that the tools here can't send.

### 21.6 The phone job bar: NOT TESTED on a touch screen

The bar shows only when `UserInputService.PreferredInput` is Touch. Studio's device emulator is switched in Studio's own toolbar, and computer-use has no app granted in this session, so there was no touch screen to test on. Nothing was substituted for it.

On a computer the full card is unchanged: "ACTIVE ASSIGNMENT", the job and customer, "Step 1 of 3 · Pick up the trash · 20%", and Quit.

### 21.7 Not measured

- **Litter's pickup rate on the screen:** the helper fires its own batches, so its refusals (105 to 702 a job) say nothing about the real screen.
- **Times as a player:** the helper teleports.

## 22. QA's ceiling recheck (Studio = main f9164b1, 220 scripts, digest 902950478; `Levels.LEVEL_13` off; one Play on Studio's simulated iPhone 17 Pro): FAIL in three places; 12 Oak Lane, the office, outdoors, the door and the jobs PASS

Gameplay's fix: 36 NoRoomAbove blocks over the taller furniture in 1B, 2B, 12 Oak Lane and 7 Birch Court, no dust in the two shut-off house corners, and doors that wait for a player in their swing.

How it was run:

- **The phone:** the simulated phone was switched on by script in Edit (Department 12's method). In Play, `PreferredInput` was Touch and Roblox's own auto-jump was on, so walking at a piece jumped the way a phone does.
- **Bodies:** tallest (Height 1.05, BodyType 1, Proportion 0; head top 6.8 above the feet), widest (Proportion 1; 6.2) and default (5.1).
- **At each piece:** the body walked at it from up to three free floor spots, once walking and once with jump held, 2.5 s each.
- **Measured every frame:**
  - the head's top against the ceiling part over it;
  - the hair's top, against the same ceiling;
  - the camera's height against the room's flat ceiling;
  - then whether the player could walk back out.
- **Ceilings:** 2B, 12 Oak Lane and 7 Birch Court are 10.0 studs high; the own studio is 13.2; OfficeA is 11.8.

### 22.1 Where it fails

1. **Maplewood Apts 2B, the default body gets up on the 4.8-stud pieces** (the dining set and the lounge chair):
   - Its jump in that room is still about 5 studs, enough to reach their tops at 20.9.
   - Each NoRoomAbove block is 0.1 stud smaller than its piece on every side (the dining set's box is x −56.4 to −48.6 and its block x −56.3 to −48.7). The body lands on that edge, with its centre just off the piece.
   - Up there the head is about 0.2 under the ceiling. The physics then shoves the body upward (vertical speed up to 32), even though its JumpPower is already 0.01.
   - Measured: head +0.34 for 0.62 s, a rerun reached +0.87; hair +1.75; camera +3.15 above the ceiling for 4 frames, out past the unit's wall.
2. **7 Birch Court, the tallest body near the lounge chair and coffee table:**
   - Head +0.57 for 0.16 s in one room run, and +0.93 for 0.17 s in one of three reruns; hair +1.90.
   - JumpPower was 0.01 when it happened: the body was standing on the coffee table's edge (allowed) and was lifted 1.3 studs in Freefall.
   - 72 more walks at the lounge chair from 36 spots stayed under (worst −0.20).
   - The same body in 2B: head +0.10 for 0.21 s at the sofa, seen in both runs.
3. **The player's own home, the studio (Maplewood Apts 1A, 13.2 studs), has no NoRoomAbove blocks:**
   - The default body, jump held at the kitchenette, gets onto the counter, then onto the upper cabinets and the hood chimney (top 12.6).
   - It stays there standing ("Running"): head top 16.67 against the ceiling at 15.60, +1.07, for as long as they stay.
   - With jump held it got up there in 2 of 3 tries from the room side (head +1.18 and +0.74), and again at the first try of a repeat. The room run had the head over for 1.30 s of one 2.5 s walk. Walking alone, the body got only as far as the counter (head −0.81).

Nobody was stuck in this Play: every try walked back out.

### 22.2 What passes

- **12 Oak Lane, all three bodies:**
  - Every piece reachable from the floor was tried, the sink counter included; the head stayed under every time.
  - Worst: tallest −0.40, widest −0.28, default −0.83.
  - Hair up to +0.66 for a moment; the camera stayed under.
  - The bookshelf and the east side table can't be reached by any body: the nearest free floor is 10.8 and 13.1 studs away.
  - One reading needs saying: with the default body, at the west side table, the head read +0.46 0.6 s after one walk had ended. It didn't come back in 47 more tries at that piece, a jump pressed at the last moment included (worst −0.69).
- **7 Birch Court, default body:** head worst −0.67; camera +0.02 for one frame.
- **2B, widest body:** head worst −0.39, hair +0.77, camera under.
- **2B, tallest body,** apart from the sofa:
  - head under at the bed (−0.56), lounge chairs (−0.04), TV stands, dining set, coffee tables;
  - camera +0.07 for one frame.
- **Westbridge OfficeA's open office** (11.8 studs), tallest and default bodies at the desk rows: head worst −0.70, camera +0.18 for a moment.
- **The own studio, tallest and default bodies:** the bed, desk, dresser and plant are fine (head worst −0.98).
- **Outdoors, default body, open grass:** jumps of 7.27, 7.26 and 7.26 studs at JumpPower 50, as before.
- **The men's restroom door, opened with its prompt (E):**
  - **From the store side:** a player stood in its swing at 538.6, −627.4 for 20 s. It stayed open and the player moved 0.00. Once they stepped out, it closed 1.8 s later.
  - **On the threshold** (539.3, −629.0) for 20 s: the same, moved 0.00. It closed 2.2 s after they stepped away.
- **The jobs, all finished with the tallest body:**
  - Apartment Cleaning for Ms. Reed in 2B: $175 + $35 tip. The quality wasn't read out, but the tip was paid.
    - Its last three marks (45, 46 and 48, between the side table and the sofa) lie past a 3.6-stud gap this body can't walk through. They cleared from 5.7 to 5.9 studs away.
  - House Cleaning for Mr. Alvarez at 12 Oak Lane: $300 + $60, 120 XP, quality 100.
  - House Cleaning for Mrs. Grant at 7 Birch Court: $300 + $60, 120 XP, quality 100.
  - The dust corners no longer stop a perfect clean.

### 22.3 For Gameplay

- **The 0.1 inset:** making the blocks as wide as their pieces, or a little wider, would close the edge the default body stands on in 2B.
- **The lift with JumpPower 0.01** (7 Birch Court's coffee table, 2B's dining set) isn't a jump. The in-air slow-down didn't stop it either.
- **The studio 1A's kitchenette** (and any piece in the own home taller than the counter) has no blocks.

After the Play the simulated device was switched off (ScaleToPhysicalSize, then stopped). The quality settings read as at the start: EditQualityLevel Level01, QualityLevel Level21, SavedQualityLevel QualityLevel10, GraphicsMode Automatic. Nothing was saved or reverted, and no QA or GP_ object is left.

## 23. QA's one full ceiling recheck (Studio = main b3c4476, 220 scripts, digest 2629692974; `Levels.LEVEL_13` off; one Play on Studio's simulated iPhone 17 Pro): FAIL in one place a player can reach (7 Birch Court's window trim, tallest body); every home, the cleaning job and outdoors PASS

**Corrected after the Play (see 23.5):** the Harvest Foods office upstairs, failure 1 below, is a sealed room that no player can get into. Its results stay here for the record, but they don't count against the fix. That leaves one fail.

The rule used is the one given: hair brushing the ceiling for a moment is fine; a head or camera that stays through isn't. A head that came back under within about a third of a second is listed below as a brush. Longer than that is a fail.

**How it was measured:**
- **Moves:** from the three nearest free floor spots to each piece, walking into it and with jump held, 2.5 s each, then walking back out.
- **What was read every frame:**
  - the top of the head and the highest visible part (hair, hat) against the room's real flat ceiling;
  - the camera against that ceiling;
  - the head against whatever is directly above it, which matters in stairwells.
- **Frame rate:**
  - Studio ran at only about 10 fps in the apartments, about 15 at Birch Court and 29 at Harvest Foods.
  - Times are therefore good to about a frame: 0.1 s in the apartments, 0.03 s at Harvest.
  - Studio wasn't the window in front, and I couldn't bring it forward.

### 23.1 Where it fails

1. **The Harvest Foods office upstairs** (Westbridge, CommercePark.KeystoneFoods, OfficeBlock.Upstairs), the room Gameplay named. *It can't be reached by a player (23.5), so this doesn't count; the readings are kept for the case where it is ever opened up.*
   - **The room:** floor 11.04, ceiling 18.32, so 7.28 studs. It has no NoRoomAbove blocks; the general rule is what acts here.
   - **Tallest body:**
     - The head goes up to **+1.01** through at every desk, chair and the table.
     - The longest unbroken stretch through was **0.69 s**, jump held near −546, −590 (Gameplay's spot, the south desk). Others:

       | Piece | Head over | For |
       |---|---|---|
       | North-east chair | +0.97 | 0.45 s |
       | South desk | +1.00 | 0.41 s |
       | South desk's chair | +0.96 | 0.38 s |
       | North desk | +0.99 | 0.36 s |
       | Table | +1.01 | 0.31 s |

     - The camera went to +1.90 (y 20.2, above the roof's top at 19.2) for 0.16 s.
     - It also sat at +0.17 (y 18.49, inside the ceiling) for several frames at a time.
   - **Widest body:**
     - The head went up to +1.01 for 0.30 s at the north-west chair, from walking alone.
     - The longest stretch was 0.50 s, jump held at the south desk's chair.
     - The camera went to +2.98 (y 21.3, above the roof) for up to 0.30 s.
   - **Default body:**
     - The head went +0.82 for 0.16 s, walking at the south-east chair.
     - The camera went to +3.25 (−550.9, 21.6, −569.1, above the roof) for 0.25 s.
   - **At rest:**
     - Standing still the head is under: tallest −0.13, widest −0.15, default −1.45.
     - Legs sink into the chairs and desks, as Gameplay said they would.
   - The file cabinets, house plant and whiteboard are fine with every body.
2. **7 Birch Court, tallest body, the window trim in the kitchen's north-east corner, beside the fridge:**
   - With jump held toward the fridge from the floor at 56, 209, the body gets wedged up on SideWallA.Window.Trim. Its root is at 58.45, 8.16, 213.4, 2 studs up, in the "Jumping" state, rising at 0.0.
   - The head stays **+0.13 to +0.18** through for **0.59 s and 0.69 s** in one run, then slides back down.
   - Repeated from the same spot for 6 s with jump held, 4 tries:
     - Two stayed under (−0.01, −0.85).
     - Two went over: +0.10 for 0.26 s, and +0.13 for 0.60 s.
   - Once jump is let go the head is back to −3.2.
   - It's shallow (the crown only), but at 0.6 s it is longer than the 0.15 s slide-back described for the new rule.
   - It's on a window trim, not furniture.

### 23.2 What passes

- **The player's own home, studio 1A** (floor 2.4, ceiling 15.6):
  - All three bodies, at the bed, desk, dresser, plant, fridge, hood, upper cabinets and counter.
  - Head worst: default −0.93, tallest −0.20, widest −0.61.
  - Hair up to +1.21 for a moment (tallest at the desk).
  - The camera stayed under except for one frame at +0.44 and one at +0.28 (each 0.02 s).
  - Last time's fail at the upper cabinets is gone: no body gets above the counter.
- **2A**, same pieces, all three bodies: head worst −0.48 (widest, upper cabinets); camera one frame at +0.49.
- **2B** (floor 16.1, ceiling 26.1), all three bodies, at every piece. The pieces include the dining set's north and west edges and the lounge chair's south edge, where the default body stood last time.
  - **Default body:** worst −0.80.
  - **Widest body:** worst −0.30.
  - **Tallest body:** one brush at the sofa, beside the side table: +0.11 for 0.34 s, root −60.2, 22.2, −28.0. Repeated: +0.07 for 0.17 s, landing on the sofa from the floor at −49, −41. The head came straight back under.
  - The camera crossed the ceiling only for single frames at the walls, up to +0.61.
- **1B, tallest body only**, same layout mirrored:
  - two brushes: +0.13 for one frame at the side table, and +0.09 for 0.16 s at the kitchenette;
  - camera +0.17 for 0.23 s against the back wall (z −27.0).
- **12 Oak Lane** (ceiling 12.0):
  - **Default body:** worst −0.87.
  - **Widest body:** worst −0.10, on the sofa back; at rest −0.50.
  - **Tallest body:** one brush at the west side table: +0.19 for 0.28 s, root −144.9, 8.2, 76.1. It stands on that side table with the head 0.28 under. A second run brushed +0.07 for one frame at the lounge chair.
- **7 Birch Court, default and widest bodies:**
  - Under anything above them: default −0.79, widest −0.14.
  - The widest's +0.28 reading was at the edge of the stairwell opening, where nothing is overhead.
  - **Tallest body,** apart from the window trim:
    - One brush at the TV stand and bookshelf: +0.23 for 0.21 s, root 58.4, 8.3, 206.9. Repeated: +0.06 for 0.02 s, stepping onto the bookshelf.
    - At last time's spot (the coffee table's edge by the lounge chair) the head is now under: −0.37 at the coffee table's west edge, and a brush of +0.02 for one frame at the lounge chair's east side.
- **Cleaning job:**
  - Apartment Cleaning for Ms. Reed in 2B, with the tallest body, finished on foot at **quality 100**.
  - The wallet shows "Job: Apartment Cleaning 175" and "Tip: Ms. Reed 35".
  - Over the whole job the head stayed under (worst −1.31); the camera was +0.23 at most.
  - Nobody got stuck in any room. Every try that didn't walk straight back could still move 4 to 10 studs.
  - My first on-foot walkers didn't get there. They went in straight lines, and pathfinding with a body-wide agent found no path. The 2B sofa runs north–south between the lounge chair and the side table, so the room's east part is reached only through a 2.8-stud gap between the dining set and the kitchenette. A path for an agent of radius 1.2 used that gap, and the tallest body walked it.
- **Outdoors** (Westbridge parking lot, asphalt), all at JumpPower 50:
  - default 7.27, 7.27, 7.26 (as before);
  - widest 7.47, 7.49, 7.47;
  - tallest 7.48, 7.24, 7.25.
  - The widest and tallest weren't measured outdoors before.

### 23.3 Camera readings that aren't the ceiling

- **Stairwells:** 12 Oak Lane and 7 Birch Court both have a stairwell opening along the west wall, where nothing is above until the upper ceiling at 23.0. The openings are at x < −146, z 78 to 92 at Oak Lane, and x < 34.8, z 200 to 213 at Birch Court.
  - The camera went into the opening above 12.0, for up to 1.89 s at Oak Lane.
  - Bodies walking back from the west side tables also climbed the stairs.
  - At Oak Lane the line from the head to the camera there often crosses the stair treads. The camera sits behind the stairs. That is the stairs, not the ceiling fix.
- **Oak Lane's east window:** with the widest body jumping at the coffee table, the camera went outside through the east wall's window to x −112, at y 12.5 to 12.8, for 0.20 s.

### 23.4 Not covered

- The Produce office upstairs.
- Westbridge's homes, including the Linden Court stairs Gameplay mentioned.
- Other low Westbridge rooms.
- 1B with the default and widest bodies.
- A real phone, and the Road Bike.
- The restroom door, as asked.

After the Play the simulated device was switched off (ScaleToPhysicalSize, then stopped). The quality settings read as at the start: EditQualityLevel Level01, QualityLevel Level21, SavedQualityLevel QualityLevel10, GraphicsMode Automatic. In Edit: 220 scripts, digest 2629692974 (= main b3c4476), `Levels.LEVEL_13` false, and no QA or GP_ object is left.

### 23.5 The Harvest Foods office upstairs is sealed (checked after the Play, without Studio)

Gameplay pointed out after the Play that the office has no way in. Its check was a box moved through all the free space in Edit, which never got out of x −551.0 to −521.5, z −596.0 to −567.0. I checked it a different way, from the repository, and found the same:

- **The build:** `tools/westbridge-build/Keystone.luau` builds the room as "upstairs, seen through the windows".
  - The UpperFloor slab covers the whole office block at 10.4 to 11.0.
  - Lining walls run on all four sides, from 11.0 to 18.32.
  - There is no stair, ladder or opening in the floor.
  - Its only holes are windows:
    - the west and south windows (12.0 to 15.6), glazed;
    - the one onto the warehouse (x −548 to −540, 12.4 to 16.4), closed by the OfficeWindow glass on the warehouse side.
  - The glass in that file isn't made non-colliding (only the door leaves are).
- **Scripts:** nothing in `src` places a player there.
  - No job, message point or window job uses the upper floor. Windows.MAX_TOP is 12, below its panes.
  - The only scripts that move a player's character are the drive test (DriveTestService) and getting out of a vehicle (DrivingService's exit spot beside the car). The client sets NPC residents and traffic, not players.
- **Not checked:** a SpawnLocation inside it, which would be in the map in Studio rather than in the repository. Gameplay's Edit check also didn't look for one.

So the verdict on main b3c4476 is **one fail a player can reach:** 7 Birch Court's window trim beside the fridge, with the tallest body (23.1, item 2). Gameplay says it has a fix on gameplay/home-headroom that is tested but not played, and not on main or in Studio.

If Executive Development gives another Studio turn, Gameplay asks for only two things:
- that corner with the tallest body;
- Lakeside Event Rentals upstairs (8.4 studs), the lowest upper floor a player can really get into, on the finished version.

## 24. QA's final ceiling recheck, two spots only (Studio = main 125954f, 220 scripts, digest 496102855; `HeadroomController` the only script changed since b3c4476; `Levels.LEVEL_13` off; one Play on Studio's simulated iPhone 17 Pro): Lakeside Event Rentals upstairs PASS; 7 Birch Court's fridge corner FAIL

The rule is the same as in section 23: a head that comes back under within about a third of a second is a brush; longer is a fail. Studio ran at about 13 fps because it wasn't the window in front. Its frames alternated between about 0.016 s and 0.2 s, so times are good to about 0.2 s.

### 24.1 7 Birch Court, the fridge corner, tallest body (head top 6.76 above the feet): FAIL

- **How:** from 56, 209, facing the fridge corner (57.5, 215.2), walking into it with jump held for 6 s, 13 tries in all.
- **Result:** in 4 of the 13 tries the head stayed through the ceiling (12.0):
  - +0.11 for 0.60 s; +0.10 for 0.52 s; +0.11 for 0.62 s;
  - +0.20, through from 2.28 s to 3.17 s into the try, about 0.89 s.
- In the other 9 the head stayed under, or touched for one frame (+0.06, 0.01 s).
- The camera stayed under: its worst was −0.04.
- **What happens** (frame by frame, in the 0.89 s try):
  - The body is in "Jumping" with no vertical speed, root at about 58.1 to 58.5, 8.2, 213.4. That is the wedge from section 23.
  - It touches the UpperFloor, the Ceiling, then SideWallA's Plaster and the Fridge. The floor is 2 studs below the feet.
  - The new slide-back does fire: the body moves back at 12 studs/s. But on the next frame, walking into the corner with jump held, it is pushed back in at 12 studs/s, until it drops out at 3.17 s.
- At this frame rate the slide-back doesn't get the head out for good while the player keeps pushing into the corner. Gameplay measured no touch at 60, 30 and 15 fps; this was about 13 fps with 0.2 s frames.

### 24.2 Lakeside Event Rentals, upstairs (floor 11.0, ceiling 19.4, so 8.4 studs): PASS, all three bodies

- **How:** 17 pieces, the same method as section 23. From the three nearest free floor spots to each piece, walking in and with jump held, 2.5 s each, so 6 tries per piece per body.
- **Pieces:** the planning table and its chairs, the south-west corner chair, the portfolio console, the workstation, the west chairs, the middle chairs, the staff room's counter and sink and its other pieces, the staff table's chairs, and the north piece.
- **Results:**

| Body | Worst head vs the ceiling | Longest over | Camera |
|---|---|---|---|
| Tallest | +0.46 at the staff table's chair (−259.6, −694.1) | 0.18 s | under (−0.04) |
| Widest | +0.14 at the staff piece by −248.3, −690.6 | 0.16 s | under, except as below |
| Default | +0.07 at the staff counter and sink | 0.13 s | under, except as below |

- The other tallest brushes, all 0.18 s or less: staff piece −690.6 +0.39 for 0.16 s; staff counter and sink +0.14 for 0.14 s; planning table +0.15 for 0.10 s; staff table's other chair +0.03 for 0.14 s; west chair −701.4 +0.02 for 0.13 s.
- **12 more tallest tries at the staff room** (4 starts, jump held, 4 s each): at most +0.20 for 0.16 s, at the staff table's chair. The counter and the sink stayed under.
- **Hair:** the highest visible part (hair, hat) went up to +1.25 with the tallest body, only while the head was brushing as above.
- **The camera** went above the ceiling's height twice with the default body. Both times it was outside the building, looking in through a window, not up through the ceiling:
  - +1.08 for 0.90 s with jump held at the planning chair: the camera was at −264.8, 20.5, −737.6, outside the south front window. The line from the body to the camera crosses that window's glass (transparency 0.5).
  - +1.22 for 0.24 s at the staff piece by −248.6, −700.9: the camera was at −238.1, 20.6, −702.7, outside the east window (glass at z −710 to −702).
  - The other default readings over the ceiling's height were 0.02 s each.
- Nobody got stuck: every try walked back out.

### 24.3 The spawn point

Gameplay listed every SpawnLocation in the place: there is only one, in the home apartment (Map.Apartment.StudioUnit). That closes the open point in 23.5. I didn't recount them myself.

### 24.4 Not covered

- Only these two spots were asked for.
- A real phone.
- A steady 60 or 30 fps. Studio couldn't be brought to the front.

**After the Play:** Studio is back in Edit, not saved, not reverted: 220 scripts, digest 496102855 (the same as on disk), `Levels.LEVEL_13` false, no QA or GP_ objects, the simulated device back to default, and the quality settings as at the start.

## 25. QA's check before the save (Studio = main 1b2be9d plus World's ff0fc71, 221 scripts, digest 2491808061, the kit's OfficePark 81817 / 2633817558; `Levels.LEVEL_13` on, as it is live; one Play on Studio's simulated iPhone 17 Pro): all four PASS

Studio ran at about 16 to 22 fps, with its slowest frames at 0.18 s, because it wasn't the window in front.

### 25.1 7 Birch Court's fridge corner and the repeats: PASS

- **The corner:** tallest body (head top 6.75 above the feet), the same 13 tries as section 24. From 56, 209, walking into the corner (57.5, 215.2) with jump held for 6 s each.
  - The head never touched the 12.0 ceiling: at most −0.40, so 0.40 under.
  - The camera stayed under: its worst was −0.04.
  - The body rose 1.7 to 2.2 studs a try and came down to the floor each time ("Running" at 6.1). It could walk away 5.4 to 7.7 studs afterwards, so it was never stuck.
  - In section 24 (about 13 fps, 0.2 s frames), 4 of 13 tries went through. Today's slowest frames were 0.18 s.
- **7 Birch Court's coffee table, tallest body:** 4 starts, walking and with jump held. Head at most −0.08. The camera touched for one frame (+0.72 for 0.01 s), otherwise under.
- **2B's coffee table** (−62.6, −36.0), tallest body: 4 starts, walking and with jump held. Head at most −0.39. The camera touched for one frame (+0.18 for 0.02 s), otherwise under.
- **Lakeside Event Rentals upstairs**, tallest body, at the spots that were worst in section 24 (the staff table's chair, the staff piece by −248.3, −690.6, and the counter): 10 tries, 4 s each. Head at most +0.20 for 0.09 s, a brush. The camera stayed under.
- **Outdoors**, default body: the jump rose 7.26 / 7.24 / 7.19 studs, against 7.27 / 7.27 / 7.26 before.
- Nobody got stuck: every try walked away afterwards.

### 25.2 The doors that close by themselves: PASS

Opened with the E key, as a player does. The state of each door was read from its Hinge every frame.

| Door | How | Result |
|---|---|---|
| Truck stop, men's room | standing in its swing on one side, 2.8 from the hinge, for 18 s | stayed open past its 12 s; began closing 1.30 s after I was out of its swing; shut 0.35 s later |
| Truck stop, men's room | the same on the other side, for 16 s | stayed open; began closing 1.68 s after I was out; shut 0.18 s later |
| Truck stop, men's room | opened and left at once | began closing at 12.10 s, as before |
| Auto Service restroom | standing in its swing, 2.8 from the hinge, for 16 s | stayed open; began closing 0.52 s after I was out; shut 0.40 s later |

- "Out of its swing" means the body is more than the door's width plus 1.5 from the hinge: 4.9 at the truck stop, 5.1 at Auto Service. DoorService checks once a second, so closing starts 0.5 to 1.7 s after leaving.
- **No push while it waited or closed.** At Auto Service the body was moved 0.79 studs as the door opened onto it (I stood where it swings when I pressed E). That's the door opening, not closing.

### 25.3 Finished garden beds far away: PASS

- **The job:** Garden Cleanup for Priya at 14 Oak Lane, done with the test helper (marks cleared by teleport, not on foot). It finished at quality 100, $50 + $10 tip. The bed has 24 plants, with its middle at −61.3, 1.2, 66.0.
- **A job in progress keeps every plant:** during the watering step, with the camera 210 and then 310 studs from the bed, all 24 plants stayed whole (transparency 0).
- **The finished bed, plant by plant:** from 18 camera spots east and south of the bed, 145 to 275 studs away, waiting 3.5 s at each:
  - no plant closer than 160 to the camera was faded at all;
  - no plant 240 or more away was drawn;
  - in between they thinned out one by one.
- **The bed as a whole:**

| Camera from the bed's middle | Whole | Fading | Not drawn |
|---|---|---|---|
| 111 | 24 | 0 | 0 |
| 155 | 22 | 2 | 0 |
| 181 | 17 | 4 | 3 |
| 205 | 5 | 9 | 10 |
| 230 | 1 | 4 | 19 |
| 255 and 310 | 0 | 0 | 24 |

- **Coming back:** at 210 it matched the way out (5 whole, 11 not drawn). At 140 all 24 were whole again.
- The two plants fading at 155 were more than 160 from the camera: the bed's plants were 139 to 175 away.

### 25.4 The paintings in both offices: PASS (checked in Edit, before the Play)

- **All 16 prints, 8 per office, are where the hand-over's table puts them** (section 3 of Interior Design's wall-art hand-over). That includes the two botanical prints that didn't change: office A's break room and office B's upper corridor.
- **The 14 new ones were each photographed from the room:**
  - each shows its picture the right way up, not the back of the frame;
  - office A's own pictures have black frames, office B's walnut, and the shop paintings gold;
  - Lakewalk Homes, The Front Door, Copper Shapes and Lake Sunrise match their source files in the upload folder, so they aren't mirrored.
- **Each sits on its wall:** half its depth plus 0.01 off the wall, 0.16 for the wide and tall frames and 0.10 for the square.
- **Nothing cuts into anything:** no part overlaps any print. The nearest piece is an office partition 0.35 past the edge of the wide frames over the armchairs, on the same side of the wall.
- **Unchanged:** each office still has 656 pieces in its furniture.

### 25.5 Not covered

- A real phone, and a steady 60 fps.
- Gameplay's shop paintings: they're on gameplay/wall-art-together, not in Studio.
- Other doors, and other garden jobs: one of each kind was asked for.

**After the Play:** Studio is back in Edit, not saved, not reverted: 221 scripts, digest 2491808061, OfficePark 81817 / 2633817558, `Levels.LEVEL_13` true, no QA or GP_ objects, the simulated device back to default, and the quality settings as at the start.

## 26. QA's Play for step k (the 11 wall paintings, the leaf piles) and step m (World's smaller trees): every item PASS

Studio was local main 520e5ca: World's smaller trees and Gameplay's paintings, both in Edit and unsaved. It had 221 scripts with digest 2073622723, the same as disk. `Levels.LEVEL_13` was on, as it is live. One Play on Studio's simulated iPhone 17 Pro, driven by taps. The Play's own profile was set to Level 10 with $500 and given UrbanLivingSkylinePrint, so it was an old owner of the skyline.

### 26.1 Before Level 11: PASS

- **Shopping, Home & Furnishings, Wall art:** "3 products · 2 new". It shows Soft Abstract Print and Botanical Print at $40, and City Skyline at Dusk as Owned. None of the 11 paintings is shown.
- **The Home app, Decorations, Front wall:** it lists City Skyline at Dusk (Owned · In storage, with its picture), the two older prints with Preview and Buy $40, and then the 10 new paintings. Each new one shows "🔒 Level 11", with Preview and a Level 11 button.

### 26.2 The Level 11 card: PASS

- **The card:** EQUIPMENT (Pro Litter Picker, Pro Push Broom, Commercial Pressure Washer); FOR YOUR HOME with the 🖼️ icon, "11 wall paintings", "$40 each · You can afford it", "Framed, for any wall in your home."; CLUBS AND EVENTS (Westbridge Running Club); and "Next at Level 13: Road Bike".
- **Its Open button** closed the card and opened Shopping's Wall art tab: "13 products · 10 new", all $40, with City Skyline at Dusk shown as Owned.
- **A note on the test tools:** the Play's first level-up came after SetLevel 10, which DevAction had already used. Its card had no lines, because the save already knew Level 11's things. After ClearUnlocks at Level 10, the next level-up showed the card above. That is the dev tools' bookkeeping, not something a player meets.

### 26.3 Buying three paintings: PASS

| Bought | Shape | Card text | Wallet |
|---|---|---|---|
| Lake at Sunrise | wide | "Lake at Sunrise is yours for good. It's in your home now." | $500 → $460 |
| Cream Bicycle | tall | "Cream Bicycle is yours for good. It's in your home now." | → $420 |
| Misty Mountains | square | "Misty Mountains is yours for good. Your walls are full, so swap it in from the Home app." | → $380 |

Each one went through the product page (Buy for $40) and the Confirm purchase sheet (price, balance, after purchase). The product page then showed "✓ Owned" and "Arrange in Home".

### 26.4 On the wall at home, the right way round: PASS

- **Lake at Sunrise** went on the front wall of 1A, at −79.0, 8.9, −27.2. **Cream Bicycle** went over the bed, at −92.0, 9.9, −60.8. Misty Mountains went into storage.
- **Each was photographed from the room:** the picture faces into the room, not a flat back.
- **Each matches its source file in the upload folder, not mirrored:**
  - the bicycle's basket is on the right;
  - the lake's gazebo is left of middle, with the willow to its right;
  - Maple Street's houses are on the right (seen through the preview, 26.5).
- **Misty Mountains** was hung on the front wall by the swap (26.5), at −79.0, 8.9, −27.1. My one picture of it there has the phone in front of it, so I haven't seen it the right way round on the wall. Its shop picture matches the source.

### 26.5 The swap and a preview: PASS

- **The swap:** Arrange in Home, then Decorations, then Front wall, then Misty Mountains "Place here". Misty Mountains replaced Lake at Sunrise on the front wall. Lake at Sunrise then showed as "Owned · In storage", so it was kept.
- **The preview:** Maple Street in Autumn's Preview hung it on the front wall in Misty Mountains' place. After the 60-second preview, Misty Mountains came back by itself.

### 26.6 The Level 12 card: PASS

"LEVEL UP! Level 12", "Well done!", "Next at Level 13: Road Bike", Continue.

### 26.7 The leaf piles: PASS

- **Sawyer Lumber's forecourt** (Forecourt Leaf Clearing, quality 100, $65 + $13 tip):
  - both piles are at −525, −794 and −455, −794, at height 0.80, the forecourt pavers;
  - the west pile grows on the pavers beside the maple's tree pit, not up in its leaves;
  - all four bags stand on the pavers, with bottoms at 0.80.
- **The Auto Spa's birch bed**, the first step of SpaVacuumBayWash (quality 100, $190 + $38):
  - both piles are at 602, −459 and 616, −459, at height 0.65, the bed's gravel top;
  - the four bags' bottoms are also at 0.65, on the gravel, under the birches and not lifted into them;
  - this is the bed's own ground: there is no paving at those spots, and the grass under the bed is at 0.

### 26.8 The smaller trees over the walks: PASS, with one note that isn't World's change

- **Maplewood:**
  - I walked the Oak Lane and Birch Court sidewalks by the yard trees whose crowns reach the walk.
  - Oak Ln 18's maple (now 17.3 high) and Oak Ln 16's birch (15.7) leave the walk clear over the head.
  - The trees World kept full size were left as they are.
- **Westbridge:**
  - the boulevard's oak at 37, −312 and the Commerce Park maple at 108, −404 stand in the verges, 7 to 11 studs from the walks;
  - their crowns are clear of the walks.
- **The note:** the yard dogwoods at 12 Oak Ln, 16 Oak Ln, 7 Birch Ct and 5 Birch Ct reach over the sidewalk. A walker in the middle of the walk is inside the blossoms, at head and chest.
  - The shrink didn't cause this: dogwoods were 13 to 15 studs (Maplewood's range) and are now 12, the minimum. Their leaves start a sixth of the way up, so they're at most about half a stud lower than before, and their crowns are narrower.
  - The leaves don't block anything.
  - This is for World or Julie, if it should change.

### 26.9 The Transport Academy's yard: PASS

From the yard, the pines along the west wall just reach the top of the wall, a few tips slightly over. That is what World described.

### 26.10 Smaller things noticed (not on the list)

- In the Front wall's list, Cream Bicycle, which hung over the bed, showed "Owned · In storage", the same words as a piece that isn't hung anywhere. For Department 12.
- "Arrange in Home" opens the Home app on My home, not on Decorations, so it takes one more tap.
- The phone's "Rotate" button read "On" at the start and "Off" after the Level 11 card's Open. *(Corrected by Department 12's trace: it was one of my taps, meant for the Level 10 card's Continue. The sideways phone was still open over that card, with Rotate at that spot. Their fixes for this and the two items above are on `phone/paintings-load` 9b9b6ff, for after the save.)*

### 26.11 Not covered

- A real phone, and a steady 60 fps. Studio wasn't the window in front.
- Only one body: the default avatar. No other homes.
- Only 3 of the 10 new paintings were bought. Three were seen on the wall and compared with their sources: Lake at Sunrise, Cream Bicycle, and Maple Street through the preview. Misty Mountains wasn't seen on the wall (26.4).

**After the Play:** Studio is back in Edit, not saved, not reverted:
- 221 scripts, digest 2073622723, the same as disk;
- `Levels.LEVEL_13` on (MAX_LEVEL 13);
- no QA or GP_ objects;
- the simulated device back to default;
- the quality settings as at the start (EditQualityLevel Level01, QualityLevel Level21, saved QualityLevel10, GraphicsMode Automatic).

## 27. QA's Play for Executive Development's wider check: the shop paintings and the smaller trees (2026-12-26)

**The setup:** one Play on Studio's simulated iPhone 17 Pro, held sideways. Studio was on local main 520e5ca, not saved (221 scripts, digest 2073622723, the same as disk), with `Levels.LEVEL_13` on. I used the tallest body the game allows (body height 1.05, body type 1, proportion 0): hip 3.09, head top 6.76 above the feet. The save started at Level 10 with $500 and owned the old skyline (`UrbanLivingSkylinePrint`). Purchases used the Play's own cash and nothing was saved.

**Result:** the paintings, the job bar's step names, Level 12's card and both jobs pass. The trees pass on four of the six streets. On the boulevard the smaller maples hang into the sidewalk at chest and head height (27.6).

### 27.1 Level 11, $40 each: PASS

The Level 11 card (after ClearUnlocks at Level 10, then XP) had the FOR YOUR HOME row: 🖼️ "11 wall paintings", "$40 each · You can afford it", "Framed, for any wall in your home." and an Open button. The Wall art tab lists 13 products (Home & Furnishings has Furniture and Wall art tabs). Every new painting is $40, marked ✓ Level 11.

### 27.2 One of each shape bought, hung and photographed: PASS

- **Bought:** Wildflowers in a Jar (tall), Lemons in a Bowl (square) and Maple Street in Autumn (wide). Cash went $500 → $380.
- **Hung:**
  - Wildflowers on the front wall, at −79, 8.9, −27.2.
  - Lemons over the bed, at −92, 9.9, −60.9.
  - Maple Street on the front wall, from the Home app's "Place here", in place of the skyline.
- **Seen:** each was photographed from the room, facing the room, upright, and compared with its source in ED's `wall-frame-2026-12-25/upload`:
  - the jar's flowers point up;
  - the bowl of lemons sits on its cloth;
  - Maple Street has its lamp posts and houses on the right.

### 27.3 One preview of each shape: PASS

From the Front wall's list in the Home app, each preview was photographed on the front wall, upright and the right way round, in a gold "preview" outline:
- Lake at Sunrise (wide);
- Rowboat at the Dock (tall): the dock on the right, as in the source;
- Navy and Gold Shapes (square): the navy circle at top left, as in the source.

Each time, Maple Street came back about 60 seconds after the tap (`PREVIEW_SECONDS` 60). One thing noticed: during a preview, the green phone button doesn't open the phone, so a second preview waits for the first to end. *(Department 12 repeated these steps and the phone opened on the first tap; the cause of the lost tap wasn't found.)*

### 27.4 City Skyline at Dusk, and the old skyline's owner: PASS

The save that owned `UrbanLivingSkylinePrint` listed it as "City Skyline at Dusk". Placed on the front wall, it showed the new painting, the purple-blue skyline over water in its black frame, upright and matching the source.

### 27.5 Both walls full: PASS

With Maple Street and Lemons hung, Morning Coffee was bought in Shopping (Confirm purchase: price $40, balance $380, after $340). The card read "Purchase complete" and:

> "Morning Coffee is yours for good. Your walls are full, so swap it in from the Home app."

It also said "Your Wallet shows the payment.", with the buttons Open Home and Done. The Home app also lists a third place, "Desk · Empty", which isn't a wall.

### 27.6 The smaller trees, walked with the tallest body

**How:**
- **The walks:** every tree with a trunk within 7 studs of a walk (81 trees). For each, the character walked 24 studs along the walk past the trunk (`Humanoid:MoveTo`), while I logged whether it got through, the camera's distance from the head, and the biggest sudden pull-in.
- **The trunks:** rays down around each of the 310 trunk colliders, to find which stand on a walk.
- **Floating:** each tree's lowest point against the ground beneath it.
- **The leaves:** the street trees on the six streets were photographed at head height beside the body. Each tree is a single mesh, trunk and leaves together, so bounds can't tell the leaves apart.

**What was seen:**
- **Nothing floats:** PASS. The only two models not touching ground are the dogwoods at 9 and 7 Birch Ct, 0.36 and 0.41 above the grass beneath. Their trunks stand on the sidewalk, whose top is at 0.8.
- **No trunk blocks a walk on the six streets:** PASS. Three trunks stand on a walk:
  - Oak Ln 16's oak at 56, 109, one of the trees kept at full size. It stands at the grass edge of the 8-stud sidewalk, and the walk past it got through.
  - Birch Ct 7's dogwood at 21, 172, also at the sidewalk's back edge. The walk got through.
  - A Commons willow at −172, −649, on the edge of the lake path (11 of 37 rays). It kept its size.

  Elsewhere, one walk stopped: the Enterprise Center maple at −64, −1290 stands in a tree pit in the paved side walk, and the walk along that walk's middle runs into it. Those eight maples kept their size, and it isn't on the six streets.
- **The camera doesn't jump under a crown:** PASS. Across the 81 walks the camera stayed 9.4 to 13.6 studs from the head, and the biggest pull-in was 2.8 studs, at the Enterprise Center. In two walks it started 1.6 to 1.8 studs from the head: Harvest Foods' staff walk along the store wall (−470, −560) and the produce bed (−509, −552). The wall behind the start point caused that, not a crown; the same walk photographed again had the camera at 12.3.

**The leaves, street by street:**

| Street | Result |
| --- | --- |
| Commerce Park's street | PASS: the maples' leaf tips reach the sidewalk's grass edge at shoulder height. The walk itself is clear (maple at −300, −404 photographed). |
| The boulevard | **FAIL, for World/Julie** (below) |
| Willow Crescent | PASS: lots 1 to 3, nothing over the walks at body height |
| Oak Lane | PASS, apart from the note below |
| Birch Court | PASS, apart from the note below |
| Main Street | PASS: its two dogwoods stand in the gap bed, 24 studs from the sidewalk |

- **The boulevard:** the smaller maples hang over the sidewalk's grass-side half at chest and head height. At −37, −387 the body standing on that half is in the leaves, while the half by the lamps is clear (photographed from behind along the walk). The ray check finds the same at the maples at −37, −282; 37, −282; −37, −498; −37, −714; 37, −714; and −37, −651 (over the lake path). The oaks are clear (37, −312 in section 26).
  - The shrink makes a crown a quarter lower and a quarter narrower. This Play can't show whether these maples touched the walk before it.
- **The note on Oak Lane and Birch Court (as in 26.8):** the yard dogwoods' blossoms cover a walker on the sidewalk (Birch Ct 7 photographed again). Oak Ln 16's full-size oak has its lowest branches at head height over the sidewalk's back edge.

**Outside the six streets:** Harvest Foods' 3-stud staff walk beside the store has a small maple's leaves at chest height (photographed).

### 27.7 The job bar's step names (Department 12's `phone/job-bar-names`): PASS

Restroom and Store Cleaning has the longest step name in the game: "Restrooms: scrub the toilets, sinks and mirrors", 47 characters. Each step on the slim bar on the phone, with its words whole:
- **Step 1:** "Restrooms first: pick up all the paper 15%".
- **Step 2:** "Restrooms: scrub the toilets, sinks 9%".
- **Step 2 past 85%:** "Restrooms 90%" beside the green "Next step" button.
- **Step 3:** a real tap on "Next step" moved to step 3, "Wipe down the coffee bar 0%".

After that tap, the full job card was open ("Step 3 of 4 · Wipe down the coffee bar and the checkout · 0%", with Quit). A tap at the card's top didn't fold it; a second tap lower down did. I saw this once and didn't try it again. The job was then cancelled. *(Department 12: not a bug. The card had folded itself before my first tap, which opened it again; the second closed it.)*

### 27.8 Level 12's card: PASS

"LEVEL UP! Level 12", "Well done!", "Next at Level 13: Road Bike", Continue (photographed). The first tap on Continue didn't close it; the second did. *(Department 12: most likely a ringing call raised the phone over the card, so the tap landed between Decline and Answer. The card now steps aside for a call: main 124e4a6, not saved yet.)*

### 27.9 One leaf job and one mowing job at 100%, with the same pay: PASS

- **Sawyer Lumber's Forecourt Leaf Clearing:** 191 marks, quality 100, $65 + $13 tip, 65 XP. That is the same as section 26 and the call's $65.
- **Yard Care at 1 Willow Crescent:** the lawn is mowed around the smaller birch, oak and pine. Marks 286/10/12/20/20, every one cleared, quality 100, $190 + $38 tip, 150 XP. That is the configured pay (190) and XP (150).

### 27.10 Townhomes 5 to 14

Not tested, as asked. Nothing there got in the way of any walk or job above, and I didn't go into them.

### 27.11 Not covered

- A real phone, and a steady 60 fps.
- Only one body, the tallest.
- The walks used `MoveTo` along each walk's middle line, plus photographs. The edges were judged from the pictures.
- The "head in leaves" counts from bounding boxes were dropped: they over-report.

**After the Play:** Studio is back in Edit, not saved, not reverted:
- 221 scripts, digest 2073622723;
- `Levels.LEVEL_13` on;
- no QA or GP_ objects;
- the simulated device back to default;
- the quality settings unchanged.

## 28. QA's check of what's new since version 134: the four Maplewood dogwoods, houses 5 and 6, the townhomes' fade, a loop of the homes (2026-12-26): every item PASS

**The setup:** one Play. Studio was on main a44d738, not saved, with the same scripts as disk (222 scripts, digest 598411908) and 314 plants tagged `FarPlant`. I used the tallest body the game allows (body height 1.05, body type 1, proportion 0): hip 3.09, head top 6.76 above the feet. The Play's own save was set to Level 13 with 50 stars and $5,000. Desktop view first; the phone part was done on Studio's simulated iPhone 17 Pro, held sideways, in the same Play.

**Result:** nothing that should stop the save. Two look notes (28.1 and 28.2) and one thing to know about the doors (28.4).

### 28.1 Maplewood's four yard dogwoods (main 0d7791b): PASS

Each sidewalk beside the four trees was walked three times with `MoveTo`, 14 studs each way of the trunk: along the middle, the tree side and the road side. All 12 walks passed. Nothing of the trees touched the head or chest, and the camera held (12.4 to no less than 10.7).

| Tree | Trunk | From the walk | Lowest leaves / blossoms over the walk |
|---|---|---|---|
| 12 Oak Ln (moved back) | −109, 98 | 10.0 | none: the crown stays over the side yard |
| 5 Birch Ct (moved back) | −32, 216 | 10.0 | none |
| 16 Oak Ln (raised) | 22.9, 52.1 | 0.9 | leaves' box 7.2 above the walk, blossoms 7.9 |
| 7 Birch Ct (raised) | 20.6, 172.1 | on the walk's edge | leaves' box 7.4 above the walk, blossoms 8.0 |

- The leaves can't be hit by rays (`CanQuery` off), so the heights are the leaf mesh's box and the lowest blossom part. The tall head top is 6.76.
- **Photographed** from behind a walker at 16 Oak Ln and 7 Birch Ct: the crown is well above the head. At 12 Oak Ln, from the walk and from above: the tree stands in the open gap between the house and the garage, with no wall pushed through.
- **Known, as Executive Development said:** a few bare low limbs of the two raised trees reach the walk's outer edge (they don't collide), and 7 Birch Ct's trunk stands on the walk's edge. Julie has that question.

**The yards' jobs, rung, accepted and finished, all at quality 100 with the configured pay:**

| Customer | Mowing | Leaf blowing | Garden Cleanup (with the raking step) |
|---|---|---|---|
| Mrs. Henderson, 16 Oak Ln | $75 + $15, 318 marks | $150 + $30, 175 marks | $50 + $10, 74 marks in 4 steps |
| Mr. Alvarez, 12 Oak Ln | $75 + $15, 319 marks | $150 + $30, 175 marks | $50 + $10 |
| Mr. Nguyen, 5 Birch Ct | $75 + $15, 319 marks | (not his job) | $50 + $10 |
| Mrs. Grant, 7 Birch Ct | $75 + $15, 318 marks | (not her job) | $50 + $10 |

Every mark was cleared. The nearest mark to a dogwood trunk was 2.3 studs (16 Oak Ln's lawn and leaves), and 4.4 at 7 Birch Ct. The jobs were finished by moving the player to each mark, so walking round the trunks with the mower was not tried.

### 28.2 Houses 5 and 6, Willow Crescent (bf02d40): PASS

**Outside, walked with the tallest body:** from the sidewalk up the driveway, along the gate path, through the gate's 3.4-stud gap, across the back patio past the back step, along the back yard, and back out the same way. Every point reached on both houses. *(Pathfinding with a wide agent hugged a gate post at first; walked straight down the gate path, it goes through.)*

**Inside, walked with the tallest body:** the outside doors are shut on purpose (28.4), so I went in by moving the player into the front room, as Residential did. Then 20 points on each house with nothing stopping the body: the front room, the back of the ground floor, both stair flights and the landing, the upstairs hall, through both bedroom doors into the front-left, rear-left and front-right rooms, back down, and to the inside of the back and front doors. The least room over the head was 0.23 (house 5) and 0.16 (house 6), under the landing's slab on the way down the lower flight. Residential noted the same.

**The new trees:**
- **House 5's pine** (−440, −1312), in place of the dogwood: 2.0 from North Avenue's sidewalk behind the yard. Walked past on the tree side and the middle: clear. Photographed: it stands inside the yard's corner. *Look note:* a few of its low branch tips show through the fence boards on the walk side. Nothing reaches over the walk.
- **House 6's birch** (−318, −1267), in place of the maple: 7.8 from its walk. Walked past: clear.
- **House 6's pine** (not changed) walked past too: clear. In the picture it stays behind its fence; the one chest touch on the walk's middle was the mesh's box.
- The two houses' other trees are 13 to 22 studs from any walk.

### 28.3 The townhomes' fade (Gameplay's bb924b5, 314 plants): PASS

Each plant's transparency read against its distance from the camera, 3 seconds after each move:

| Where | Under 30 studs | 30 to 50 | 50 to 80 | Over 80 |
|---|---|---|---|---|
| West end | 28, all whole | 45, all whole | 64, 33 mostly faded | 177, none drawn |
| Middle | 59, all whole | 99, all whole | 137, 74 mostly faded | 19, none drawn |
| East end | 28, all whole | 48, all whole | 70, 41 mostly faded | 168, none drawn |
| Away at Willow Crescent | | | | 314, none drawn |
| Back in the middle | 59, all whole | 99, all whole | 137, 74 mostly faded | 19, none drawn |
| After a respawn, middle | 59, all whole | 98, all whole | 138, 75 mostly faded | 19, none drawn |
| After a respawn, west end | 27, all whole | 46, all whole | 64, 34 mostly faded | 177, none drawn |
| **Phone:** west end | 52, all whole | 39, all whole | 74, 44 mostly faded | 149, none drawn |
| **Phone:** middle | 79, all whole | 75, all whole | 125, 50 mostly faded | 35, none drawn |
| **Phone:** away, then the east end | 30, all whole | 48, all whole | 71, 38 mostly faded | 165, none drawn |

- No plant within 50 studs was see-through at any moment read, and none past 80 was drawn.
- All 314 stayed on the client throughout.
- Photographed down the courtyard on the desktop view and on the phone: the near beds whole, the far window boxes bare.
- **Not judged:** how smooth the fade looks. Studio can't show that; a real screen has to.

### 28.4 A loop of all three home groups: PASS

- **All 33 homes are there:** 9 small homes on Willow Crescent, 14 townhomes, 5 + 5 flats.
- **The doors:** the homes' outside doors stay shut until buying exists. Only HomeTestEntry's five doors open: Willow Crescent 1's front, townhome 1's front and back, the apartments' glass entrance and flat A2's front. **All five opened** from their "Open" prompts and closed again. So "every front door opens" holds only for those five, by design.
- **Nothing floats:** all 36 lot trees stand on the ground, and all 314 plants sit on soil or a box.
- **Nothing missing:** photographed from above, the crescent's bottom (houses 4 to 7) and the apartments with the townhomes behind: whole.
- **No leftovers:** no QA or GP_ objects.
- **The console:** no script errors. Only Studio's usual lines: DataStore API off, TexturePack upload refused, a few asset hashes not found, and a "Head" joints notice from my own change to the body.

### 28.5 Not covered, and one thing seen

- A real phone, and a steady frame rate.
- Only one body, the tallest.
- No bike or car through the courtyard.
- **Seen:** my own SetLevel raised a Level 10 card ("Maplewood Professional") whose Continue didn't respond to Studio's mouse input. Studio's GUI hit test also found nothing anywhere on screen, so I take it as the tool, not the game *(wrong cause: see 29.5)*. I hid the card on that client to go on. The card showed "Jobs finished 0" and "Wallet now: $0" because it was raised by SetLevel before any job.

**After the Play:** Studio is back in Edit, not saved, not reverted:
- 222 scripts, digest 598411908;
- 314 plants tagged;
- no QA or GP_ objects;
- the simulated device back to default;
- the quality settings unchanged.

## 29. QA's check of what's new since version 135: 7 Birch Court's maple out, its dogwood on the grass, the far single trees' lighter detail, a quick loop (2026-12-26): every item PASS

**The setup:** two Plays, nothing saved. Studio's scripts were version 135's (222 scripts, digest 598411908). Disk has 234 scripts; the 12 extra are Level 14's, switched off and not in Studio yet, as Executive Development said. World's two kits match in Studio (Maplewood 12241 / 2951425926, Scene 19417 / 693437795). I used the tallest body the game allows (hip 3.09, head top 6.76). The first Play's save was set to Level 13 with 50 stars and $5,000; the second Play was a fresh Level 1 save. Desktop view first, then Studio's simulated iPhone 17 Pro held sideways, in the same Play.

**Result:** nothing that should stop the save.

### 29.1 7 Birch Court's big front maple is out (870d2c2): PASS

- **In Edit:** the lot's Trees folder holds two dogwoods and two blossom trees; no maple. The maple is in ServerStorage (GreyboxReplaced), so nothing of it is in the world.
- **Nothing invisible:** a box 8 × 12 × 8 around the old spot (23.25, 156.35) holds only the lawn, the sidewalk and the ground.
- **Walked across the spot three ways** with the tallest body (east to west along z 156.35, and north and south along x 23.25): nothing stopped the body.
- **No hole or patch:** the ground there is the lawn (grass, 0.30 up), the ground under it and the sidewalk, as on the next lots. In the picture from above the corner, the lawn runs whole from the fence to the walk.

### 29.2 The dogwood on the grass strip (f1b9fa3): PASS

The trunk is at (23.0, 172.11), 1.0 stud off the walk's edge (the walk runs x 14 to 22). Its trunk collider is 0.86 studs across from the centre.

**Walked both ways with the tallest body**, z 158 to 186 and back:

| Line | North | South |
|---|---|---|
| Tree side (x 21.4) | passed; pushed aside 0.67 | passed; pushed aside 0.30 |
| Middle (x 18) | passed, clear | passed, clear |
| Road side (x 14.8) | passed, clear | passed, clear |

- On the tree-side line, 0.6 from the walk's edge, the shoulder brushes the trunk collider and slides past it. Nothing is in the way on the walk itself.
- The camera held (12.4 to no less than 10.6).

**Ridden by bike** (the cruiser, full speed 26), z 145 to 200 and back, on four lines: the walk's tree edge (x 20.8), its middle, its road edge and the road (x 11). All 8 rides passed at full speed, nothing touched, the camera steady. Photographed riding past: the crown is well above the rider's head.

**The yard's jobs at Mrs. Grant's:**
- **Mowing** (with the tall body), $75 + $15, quality 100, all 319 marks cleared. 17 marks lie within 7 studs of the trunk, the nearest 2.1 away. I walked the body to each of them in turn, around the trunk, and every one was reached (within 1.6 studs) and cleared.
- **The mower** is built not to collide, so only the body could catch on the trunk. In the second Play I walked it round the trunk at about 2.5 studs with the mower out: each point reached within 0.9. Photographed: the mower sits right beside the trunk, cutting.
- **Leaves:** her yard has no leaf blowing; its leaves are Garden Cleanup's raking step. That job paid $50 + $10, quality 100, with all 74 marks cleared in 4 steps. None of its marks is nearer than 12.4 studs to the trunk.

### 29.3 The far single trees' lighter detail (cd2a38c): PASS

This was a look, not a re-measure.

- **What's set:** in Edit, the single trees' meshes are on the lighter setting across Maplewood, the park, Main Street, the Commons, the crescent, the apartments and the rest of Westbridge. The woods (Map.TreeLine, 418 meshes) are unchanged: none is on it.
- **Pop check:** the lighter detail switches in past 250 studs, so I photographed the same tree with a long lens from just inside and just outside that distance:
  - the park's oak at 238 and 285 studs;
  - the Commons' planter trees at 235 and 285;
  - house 5's oak on Willow Crescent at 235 and 285.

  Each pair looks the same: same outline, same leaves, nothing thinned or changed in shape. The Commons pair was repeated on the phone with the same result.
- **Riding and walking views:**
  - **Desktop:** riding up Birch Court; Oak Lane; the Commons; Willow Crescent; down Market Street past the apartments; and the woods behind Birch Court from above the road.
  - **Phone:** Birch Court, the crescent, the apartments, and riding on Oak Lane.

  The near trees are full, the far ones read as trees, and none was missing leaves or looked flat. The woods look as before.
- **Not judged:** the moment of switching while moving. Studio's video can't be read here, so this rests on the still pairs. A real screen would show a pop best.

### 29.4 The quick loop: PASS

- Joined as a new Studio save at Level 1.
- The first call (10 s after spawning) expired before I took it. The next, Garden Cleanup at 18 Oak Lane, was accepted and finished: $50 + $10, quality 100, 25 XP.
- **The console:** no script errors. Only Studio's usual lines: DataStore API off, TexturePack upload refused, a few asset hashes not found, the long-known 203785492 avatar-item line, and the "Head" joints notice from my change to the body.

### 29.5 Not covered, and a correction to 28.5

- **Not covered:** a real phone, and a steady frame rate.
- **The Level-up card's Continue does work.** In 28.5 I wrote that it didn't respond to Studio's mouse input and took that as the tool. The real cause: Studio's mouse tool lands 58 pixels below where it's told, the height of the top bar, so my clicks hit under the button. Clicked 58 pixels higher, Continue closed the Level 10 card and, in the second Play, a natural Level 2 card. Nothing in the game is wrong.

### 29.6 The red house in World's crescent pictures 03 and 04: still loading, nothing missing: PASS

Executive Development's added check. The red house on the right edge of World's 03 (before) and 04 (after) is **3 Willow Crescent**, about 50 studs from that camera. In 04 its porch railing and a window's bars are gone, and a window box shows.

1. **In Edit:** the house has all of them, in place and visible (no transparency, no tags):
   - six railing pieces (the porch's four and two at the back of the lot);
   - the window bars;
   - the two window boxes, which sit behind the porch railing.

   From World's camera, the window box can only be seen where the railing is missing.
2. **In Play, at World's spot,** right after arriving: the red house had no railing, its window box showed, and its side window had no bars, just like 04. The blue house beside it was missing its window bars and porch railing too. After 38 seconds, with Studio's load queue empty, all of it was there, as in 03. I walked up to the porch: the railing on both sides, the bars on both front windows, the boxes behind the railing. Walking back to the spot, everything stayed.
3. **Not a distance swap.** The missing pieces are all unions, whose shapes load after the rest of the house. All 63 railing and window-bar unions on the crescent's homes are set to full detail at every distance, so they can't change with distance. The tree change (cd2a38c) touched only the trees' kit, not the houses. So this is the same on every house and was already so in version 135. 04 was most likely taken sooner after joining than 03 (not seen).

Nothing is missing; this doesn't hold version 136.

**After the Plays:** Studio is back in Edit, not saved, not reverted:
- 222 scripts, digest 598411908;
- no QA or GP_ objects;
- the simulated device off;
- the quality settings unchanged.
