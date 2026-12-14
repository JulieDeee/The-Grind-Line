# Mobile playtest review (2026-12-13, published version 484, Server Authority on)

Your report, checked against the code and the place. **Nothing has been changed yet.** Each item
has its cause, the fix proposed, and an estimate.

## Priority 1: gameplay

| # | Issue | Cause found | Fix proposed | Estimate |
|---|---|---|---|---|
| 2.1 | Can't ride to a mowing job | `Config/Vehicles.luau` ON_FOOT bans riding from accepting the call to the end of the job, for Lawn Mowing, Grounds Mowing, Dog Walking and Group Dog Walk (a Milestone 6 decision). The mower and the leash only appear on arrival, so the ban on the way there does nothing useful. | Use the same rule single deliveries already have: ride on the way there; you're taken off the bike automatically on arrival; the work itself is on foot; ride again when it's done. Applies to all four jobs. Running Club stays on foot. | 1 h |
| 2.2 | Shops too dark to see dirt when sweeping | Each shop has 4 to 6 ceiling lights at brightness 0.3 (houses use 1.1). Spoke & Pedal and Hartwell also lack the window glow that Maple Market and Threads have. The sweeping dust is the brown apartment-dust texture, close to Spoke & Pedal's brown wood. | (a) A dark grey dust with pale grit for sweeping, so it shows on wood and concrete. (b) Shop ceiling lights to about the houses' brightness, and the window glow on Spoke & Pedal and Hartwell. Shadows stay off in shops (no phone cost from shadows; the number of lights is unchanged except one per window). Not proposed: changing the whole world's ambient light. Before/after screenshots for your approval. **Note:** the game has no night; the clock stays at mid-afternoon. | 2–3 h |
| 2.3 | Couldn't tell which apartment | Miss Reed is in 2B, upstairs at the back. The trail is right, but the floating pin above her flat sits almost directly over the front door labelled **2A**, and the distance shrinks to a few metres there. Outside there's no sign for 1B or 2B or the back stair. | The card and pin say "Apt 2B · upstairs, back stairs"; the trail ends at the flat's door, then the room; the door is highlighted when you're close; number plates for 1B and 2B by the back stair and door. | 3–4 h |
| 2.4 | Furniture takes about 15 s | The server builds every furniture and clothing model, one after another, after the map props and cars. A player's own pieces wait for the whole catalogue. Later joiners on the same server don't wait. | Build the player's own pieces first, as soon as they're asked for; the rest follows in the background. Expected: 1–3 s for the first player on a new server, under 1 s otherwise. No change to saved data. | 1–2 h |

## Priority 2: visual and phone polish

| # | Issue | Cause found | Fix proposed | Estimate |
|---|---|---|---|---|
| 3.1 | New in Maplewood card | The description's width doesn't allow for the Open button, so every line runs 4 px under it. The card measures the screen once, at the moment the phone closes, before the device has finished rotating, and never again. | Leave room for the button; measure the real screen; lay out again whenever the screen size changes (rotation). | 45 min |
| 3.2 | Rider's posture | The pose comes only from the two generated animations; nothing places the hands on the grips or the feet on the pedals, and the bike hangs at a fixed height. | A new riding pose with a slight forward lean, plus Roblox's IKControl to put hands on the grips and feet on the pedals for any body size. Tested with small, average and tall avatars. | 4–6 h |
| 3.3 | Tree through the shop walls | Both flowering dogwoods on Main Street are in 7-stud gaps between shops, with canopies about 17 and 25 studs wide: one between Spoke & Pedal and Threads, one between Threads and Hartwell. The other shops have none. | Move each forward to the front of its gap and reduce it so no foliage enters a building. Screenshots for your approval before saving. | 1 h |
| 3.4 | Default wallpaper | — | 3 or 4 free default options shown to you as pictures first. | 1–2 h |

## Priority 3: Preferred Work (checked; no change needed)

How it works: each call, a 50/50 roll picks either the jobs that give the preferred skill or the
other jobs. If there are none of the other kind free right now, any job can ring. An active
course takes the place of Preferred Work while it lasts.

| Skill | Jobs that count |
|---|---|
| Logistics | Grocery, Threads and Hardware deliveries; Grocery, Threads, Hardware and Main Street routes |
| Property Maintenance | Fence Painting; Window Cleaning (also Cleaning); Pressure Washing (also Cleaning) |
| Landscaping | Garden Cleanup, Lawn Mowing, **Leaf Blowing**, Grounds Gardening, Grounds Mowing, Full Grounds Gardening |
| Cleaning | Floor Sweeping, Grounds Cleanup, Apartment Cleaning, House Cleaning, Window Cleaning, Pressure Washing |
| Animal Care | Dog Walking, Group Dog Walk |
| Automotive Care | Car Wash |

- **Leaf Blowing is Landscaping**, so with Maintenance chosen it was one of the "other half".
- **Your 75% deliveries** fits the design: deliveries can ring for most customers and shops, so
  when no other work is free at that moment, the call can still be a delivery. A real count
  needs about 100 calls; Claude can count them in Studio with the real call code (about 30 min).

## Priority 4: wallpaper shop (plan for approval; not part of the fixes above)

- **Price:** Roblox allows developer products from 1 Robux, so 5 is allowed. Roblox keeps a
  share of each sale.
- **How:** one developer product per premium wallpaper. Each purchase is confirmed by the
  server (receipt), saved to the player's profile once, and never charged twice: owned ones
  show Equip, not Buy. Free and in-game-cash wallpapers use the existing Shopping flow.
  Wallpapers are cosmetic only.
- **Your part:** the 20 products are created in Creator Hub (Claude doesn't have the scope to
  create them).
- **Standard prices (your decision):** for example $1,000 to $3,000 each; a level 10 player in
  your session earned about $4,200 an hour.
- **Designs:** 26 pictures (1 free, 5 standard, 20 premium), each checked for readable icons
  and text, shown to you in batches before anything is built.
- **Estimate:** 6–8 h for the system plus the design time. Fits best as a small milestone of its
  own after the fixes, since Westbridge is the next priority.

## Server Authority (guide session 8)

Your report mentions no movement problems, which is a good sign. It can't be marked as passed
yet. Still needed: rows 8.1 to 8.15 of the guide, including FPS and memory, the thumbstick under
the full-screen phone, the shutdown pay, Preferred Work after rejoining, and two players.

## Priority 1 results (approved 2026-12-13; Studio, place version 487, commit ff5eda7)

| Fix | Tested in Studio | Result |
|---|---|---|
| Ride to mowing and dog walks | Accepted a mowing job and rode at bike speed; rode up to the lawn's edge: taken off the bike ("Mowing jobs are on foot") and the bike parked beside the lawn; Ride refused while mowing; after finishing, rode away. A dog walk accepted while riding: still riding on the way. | ✅ Studio. Note: arriving in the middle of a lawn (not possible when riding there normally) sends the bike to the Garage, since bikes never park in a work area. |
| Own furniture first | 3 furniture pieces asked for 3 s after a new server started arrived in 0.4 s (before: about 15 s, after the whole catalogue). | ✅ Studio. The phone check is yours (furniture on a fresh server). |
| Apartment 2B | Card: "Head to Maplewood Apts 2B · upstairs, back stairs". Pin: "Miss Reed · Apt 2B". The trail goes round the back and up the stair to 2B's door; the door is outlined in gold within about 6 m; in the hall the guide moves on to the room; arriving starts the job. Plates "1B · 2B" over the back door and "1B · 2B ↑" at the stair's foot. | ✅ Studio |
| Shop light and dust | Before and after pictures of Spoke & Pedal sent for your approval. Not applied yet. | ⏳ Your approval |

## Priority 2 results and the clothing fix (approved 2026-12-13)

| Fix | Tested in Studio | Result |
|---|---|---|
| **Threads clothing see-through (priority)** (commit 21440ea) | Cause: Roblox doesn't draw the body under layered clothing, so the game made the avatar's own layered top invisible, which left the torso and arms see-through under the Threads top. Reproduced with a layered zip hoodie: arms and sides missing. After: the avatar's own layered pieces are set aside while a Threads piece covers them and come back afterwards. Tried on the Leather Jacket over the hoodie: full jacket with arms. Threads runners over layered shoes: fine. After the try-on ended the hoodie came back and nothing was left behind. | ✅ Studio. Covers every Threads top, bottom and pair of shoes. Your check: your own avatar on the phone after publishing. |
| New in Maplewood card (commit 4acb108) | Every row's text now ends 6 px before its Open button (it ran 4 px under it). The card measures the real screen and lays itself out again whenever the screen size changes. Laid out again with no errors. | ✅ Studio. Your check: turn the phone with the card up. |
| Trees through the shop walls | Both dogwoods narrowed so their canopy stays inside the 10-stud gap; height and spot unchanged. No leaves inside Spoke & Pedal, Threads or Hartwell. Approved by you; applied to the place (version 493) and the kit (MainStreet gap beds). | ✅ Studio |
| Shop light and dust (Priority 1, approved) | Brighter ceiling lights reaching the floor in all four Main Street shops, plus the warm window glow at Spoke & Pedal and Hartwell (Maple Market and Threads had it). Checked inside all four in a play test: matches the approved picture. Floor Sweeping dust is darker (all Floor Sweeping jobs). Applied to the place (version 493) and the kit. The Community Center is unchanged. | ✅ Studio (lights). Dust: in the code, not seen on a job yet; your phone check. |
| Rider's posture (commit 1e6d8a2) | Cause: the bike was too big for a standard avatar (saddle higher than the avatar's hips standing), so the feet could never reach the pedals. The generated animations also didn't reach other players under Server Authority (they saw a standing rider). After: the bike is made to fit the rider's legs (about 72% of its old size for a standard avatar, full size for long legs). The server adds IKControls (hips on the saddle, body leaning forward, hands on the grips, feet on the pedals) that every screen sees. The pedals turn with speed; the right foot goes down when stopped. Tried with small, average and tall avatars. Getting off removes it all. | ✅ Studio. Not tried: a fitted basket or rack on the smaller bike; two players. |
| Default wallpaper | Green Ribbons is every phone's starting wallpaper. The Wallpapers app (35 pictures: 10 free, 10 for $1,000, 15 for 5 Robux) is built and tested in Studio; see WALLPAPER_PROMPTS.md "In the game". | ✅ Studio. A real Robux purchase and the phone check are yours after publishing. |

## Wallpaper shop: your decisions (2026-12-13)

- About 20 wallpapers made with OpenArt: cool, graffiti, paint splash, euro, punk, rock, car
  guys. Portrait, suitable for ages 10+, no logos, real brands or offensive text.
- **5 for in-game cash** (suggested $1,000 to $3,000 each; your call) and **15 for 5 Robux each**.
- The default wallpaper stays free.

**Creating the 15 Robux products in Creator Hub (your part):**

1. Go to create.roblox.com, open **Creations**, then The Grind Line experience.
2. In the left menu open **Monetization > Developer Products**.
3. Click **Create a Developer Product**. Name: the wallpaper's name (for example "Wallpaper:
   Neon Drift"). Description: "A phone wallpaper for The Grind Line". Icon: the wallpaper picture
   (Claude gives you the files). Price: **5**. Click **Create**.
4. Repeat for all 15. Then copy each product's **ID** (the number on its row, under the "⋯"
   menu: Copy Asset ID) and send Claude the 15 IDs with their names.
5. Claude puts the IDs in the wallpaper list. The server confirms each purchase (receipt), saves
   it to the player once and never charges twice.
