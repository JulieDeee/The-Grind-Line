# The home buying pages on the phone (Department 12, 2026-12-27)

**Status (2026-12-31): on main, switched off, not in Studio. Ready for their Studio turn: sections 5 and 6.** The pages are the ones
Julie approved on 2026-12-27, with her changes from the same day: no welcome gift, the trade-in's amount open, no selling page.

One switch opens everything: `Levels.HOMES_FOR_SALE` (Gameplay's). While it's off, the Home app is today's, no bar or call exists, and nothing is
asked of the server. What the server answers is in [HOME_BUYING_SERVER.md](HOME_BUYING_SERVER.md).

**In Studio:** everything of home buying goes in together, in one turn (section 5).

## 1. What a player sees

| Step | Page | What it asks the server for |
|---|---|---|
| His call | Mr. Lockwood on the phone's screen: what homes start at and what the player has; **Not now**, **Visit him** | `Answer` |
| Find a Home | the homes for sale with prices, "You can buy it" or "$3,700 to go", and what's coming later | `GetHomeMarket` |
| One home | the plan, what comes with it, the furniture line, how many pieces fit; **Buy**, **Visit** | |
| Looking round | a bar on the game's screen: **Leave**, **See another**, **Buy** | |
| Buying | the price, the cash and what's left; or trading in and keeping both; "Are you sure?" | `Buy` |
| Welcome home, Moving in | the key, the First Home medal; "Bring my furniture?", "Live here from now on?" | `Bring`, `Live` |
| The design visit | Ms. Costa, three looks, a room at a time, the furniture, what was spent | `Visit`, `Look`, `Finish`, `Metal`, `BuyItem`, `HomeAction` |
| Rooms | walls and floor by room, a kitchen's and a bathroom's metal, the furniture places, Pick a look, Put everything away | `Finish`, `Metal`, `HomeAction` |
| Decorations, My Homes | the places for prints; every home, the way there, Live here, Decorate | `HomeAction`, `Live` |

**Rules the pages keep**
- Every price is the server's or the config's. The page sends the number it showed; a number that changed is refused and the page asks again.
- Trying is free, and the button that pays has the price on it. A home, and furniture bought from the phone's pages, ask "Are you sure?" first.
- One request at a time: the button says "One moment…" until the answer is there.
- A look costs only what it changes (`InteriorRecord.lookCost`), so it can be $200, $450 or "Yours already".
- "Furniture isn't included." always shows, with what this player is missing. It never stops anyone from buying.
- Trading in shows only while `Homes.TRADE_IN` is on, always with the server's amount ("You get back $X"). No text says where that amount comes from.
- Walking out of the home ends a try: the walls go back and nothing is paid.
- **The metal finish (2026-12-28; Julie said yes to its pictures the same day).** A room with a kitchen or a bathroom has a third choice after the walls and the
  floor: Silver "Included", Chrome and Gold with their prices, or "Yours" once bought.
  - At home it's a third tab, **Metal**, in the room's panel, and it's tried on the kitchen itself. Away from home a drawn kitchen or bathroom shows it, with the
    swatches beside it.
  - One that's theirs has **Use it** in place of **Keep**, and the page sends `price = 0`.
  - The kitchen's and the bathroom's are bought apart. A condo's kitchen is in its living room, so that page says "Kitchen metal".
  - A look never changes it: a look is tried with the player's own metal under it, and the page says "Your metal finish stays."
  - The names, the prices and what's theirs come from `Config/Interiors` and `Util/InteriorRecord`; what it covers in words is `METAL_ABOUT` in `Util/HomeBuying`.
- No countdowns, no "only one left", no gifts, no Robux.

## 2. The files

| File | What it is |
|---|---|
| `Controllers/HomesApp` | the pages' data, the buttons, the requests, his call, the walk round a home |
| `Phone/HomesView` | how each page and the call are drawn |
| `Phone/HomeBars` | the bars and the panel on the game's screen |
| `Phone/HomePictures`, `Phone/FloorPlan` | the drawn homes and rooms; a home's plan from `Config/HomePlans` |
| `Util/HomeBuying` | the sums and the words, no Roblox APIs |
| `Config/Realty` | Lakewalk Realty's people, their lines, and the kinds of homes |

Changed: `HomeApp` (hands over to `HomesApp` while the switch is on), `PhoneController` (below), `ShopApps.count`, `ActionBar.open` (a light bar; Shopping's is as it was).

## 3. For the other departments

**Vehicle Gameplay (T&L), `PhoneController`, for review.** The driving call strip isn't touched. New:
- `homeHeader` and `setHeader`: the Home app names its page and shows a small pill (the cash, or which home). Every other app's header is as it was.
- `overCall` and `drawOtherCall`: his call over the phone's screen, under a customer's. It refuses while a customer's call rings, or the player is driving or on a bike.
  `IsRinging` is true while it shows.
- `putOtherCallAway` (T&L's review): his call goes when the player becomes the driver (vehicle or forklift), or a customer rings. The phone goes down if his call raised it.
  For a customer's call it stays up and counts as raised by a call, so the strip works as always, and his ringing stops. If he's still ringing once the player is out of the
  vehicle, he's shown again. On a bike a call that's up stays up; a new one isn't shown there (the server doesn't ring them on one).
- A call the player made (`mine`) also ends when the phone goes down (`setOpen`): the server has no timer for it. The bell on the call's screen works for his ringing call.
- `PhoneController.OpenHome(page, homeId?)`: for the talks at the desks. Pages: `"find"`, `"home"`, `"designer"`, `"looks"`, `"mine"`, `"rooms"`. Nothing at the wheel.
  Mr. Lockwood's desk: `OpenHome("find")`. Ms. Costa's: `OpenHome("designer")`; it finds the home itself (the bought one they live in, else the newest) and opens Find a Home
  for somebody who hasn't bought one.
- The phone sends `HomeDeal("Answer", { group, answer = "Heard" })` once, when his call is first on the screen (Gameplay's section 6).
- Seven more things in what `HomeApp.init` gets, and `HomeApp.phoneMoved()` when the phone goes up or down.

**Whoever builds the visits and the rooms: `HomesApp.setWorld({ ... })`.** Each part is optional, and its button isn't there until it's given:

| Part | What it does | Who | Without it |
|---|---|---|---|
| `visit(homeId): (boolean, Vector3?)` | "you may go": that home's doors open for them from now on. Also where the trail leads, its front door | Gameplay | no **Visit**, and **Buy** is the main button |
| `leave()` | the visit is over: Leave, another home, walked well away, stopped on the way, or **bought, when they may be standing in it** (nobody is moved) | Gameplay | the bar just closes |
| `desk(): Vector3?` | where Mr. Lockwood sits | Gameplay | a line says where he is; no **Call Mr. Lockwood** |
| `paint(homeId, record?)` | shows paint and floors on the home's own walls; `nil` ends it | Interior Design (`InteriorController.tryInterior`) | colors and looks show as pictures on the phone |

`at`, `inside` and `piece` are linked to `HomeController` already.

**A visit, step by step** (the player walks there; [CONDO_BUYING_TO_OPEN.md](../world/CONDO_BUYING_TO_OPEN.md), section 3). **Visit** asks `visit(homeId)`, says "Follow the gold trail to Condo A2" and puts
the phone away. The bar waits until `inside(homeId)`. On the way the home's page has **Stop directions** in place of **Visit**. A job that starts takes the trail's place and ends the visit, as it
does for any directions. At the door the trail stops by itself, and the visit goes on until they're 100 studs away. The same distance ends it after they've been inside, so the balcony and the stairs don't.

**Residential.** The plan's numbers, rooms and places are read from `Config/HomePlans`. A place still marked `proposed` doesn't show. Julie approved condo A2's twelve on 2027-01-01, so its walls
show now; the chest's top waits for the chest. A home with none still says "… has no places for decorations yet."

## 4. Tested

- `tests/homepages.luau`, on the real `HomeService`, `HomeBuyingService`, `HomeSave` and `InventoryService`: every page's words and requests, not enough money, a price that
  changed, a lost answer, a second tap, both ways to buy a second home, walking out, furniture moved and bought twice, his call in every case, Back, and a phone that turns.
- The metal finish on the same server code: the exact requests, paid once, back for nothing, kitchen and bathroom apart, not enough money, under a look, none in a bedroom.
- Every page, the bars and the call drawn from the code on seven phone sizes and five screens, measured (no text cut off) and compared with the approved pictures.
  The metal finish too, and on an iPhone 7 held upright.
- `PhoneController`'s own part, run from its source with stand-ins: his call at the wheel, on a bike, and with a customer's call coming in.
- **Played in Studio on 2026-12-31 (section 5). Not tested on a real phone.**

## 5. The Studio turn (2026-12-31)

**DONE on 2026-12-31 (Gameplay), switched off, saved in version 174: all 35 modules in the tables below are in Studio as main has them** (its "Main" figures, read back 35 of 35; Studio has 559 scripts). "Studio now" is what version 172 has, and the way back.
None of them has to stay out of a save any more (Turn 3's doors still do). The plays of steps 2 and 3 passed, except these:
- "Visit a home for sale, then go back home" waits for Turn 3, which links the visit and the doors. His desk isn't linked yet either, so the call only says where he is.
- Found with the switch on, for Department 12, before homes open: the studio's plan draws its furniture places 13.6 studs too far left. `FloorPlan.ofStudio` centres them, `HomeBuying.places` doesn't. The condo's are right.
- Found with the switch on: "Find a Home" is cut to "Find a" on the small phone held sideways.

**Until this turn, Studio keeps its own copy of 22 modules:** 18 without home buying, `Phone.ShopView` as it was before home buying's words in Shopping (2026-12-31), and the three interior modules as they were before home buying's inside went on main (0e591d1e, 2026-12-31). The 18 were rebuilt on disk and compared line by line with main.

- **Main is already level.** No live fix is only in Studio: every line that only Studio has is one home buying replaces. Nothing has to be carried over.
- **So the turn is plain:** the 22 become main's files, the new modules go in, and Studio and main hold the same files again.
- Studio's sums below come from the save notes. Three weren't in the notes, so they're only main's text from just before home buying: `HomeController`, `V5Start` and
  `PlayerDataService`. **Read all 22 in Studio before writing.** A sum that differs means somebody changed that module since: stop and compare it first.

Length / sum by `h = (h*31 + byte) % 2147483647`, then the first 12 of the sha1. Main's were taken at 90789600, except `Server` (init) and the three interior modules, taken at 0e591d1e; check them again on the day.
**Checked again on 2026-12-31 (Gameplay): 30 of the 33 are as listed, and three have new figures.** `Levels` and `AchievementLogic` carry Level 16's code since a3532214 and 85016a3a. Nothing shows:
`Levels.LEVEL_16` is off, and the medal's new rule only touches Dog Visits, a job Studio doesn't have. `HomeSave` keeps what a player has spent on each home's paint, floors, looks and metal finishes (`spent`).

| Module | Studio now | Main |
|---|---|---|
| `Client.Controllers.PhoneController` | 115608 / 115499158, 7097cc54d94e | 121387 / 240175898, 03d8442db774 |
| `Client.Controllers.HomeApp` | 30527 / 1244692696, fea421d8a345 | 31317 / 1465589580, 76f58b488a54 |
| `Client.Controllers.ShopApps` | 99788 / 1299754277, 2dc20f63d426 | 101500 / 390290127, 4599b792125d |
| `Client.Phone.ShopView` | 22339 / 404766328, 8b9f3772b767 | 22839 / 2127890169, 30d4eb3d27ea |
| `Client.Phone.ActionBar` | 3658 / 1753566282, 8c1d0a469aa9 | 4005 / 497153878, bd2485be1860 |
| `Client.Controllers.HomeController` | 13007 / 581277321, 0581aac3740d | 18988 / 1949332220, a0696b1b5011 |
| `Server.Data.Inventory` | 10196 / 453589850, d67ef053d80e | 11347 / 563169610, 0ea82344e896 |
| `Server.Data.Template` | 10674 / 763589947, 2e641f88839f | 11339 / 1832130060, 1b3e51b1dd73 |
| `Server.Data.V5Start` | 7163 / 1189238197, 5cd5df7b4b7a | 7459 / 2075846795, afaf8a10c0f1 |
| `Server.Services.AchievementService` | 6836 / 1506913280, 86a9f343ab77 | 6913 / 1823906667, 6c062bafb873 |
| `Server.Services.HomeService` | 10331 / 583223486, 08fb95fd64ec | 12081 / 1747697533, c3536f2e09f6 |
| `Server.Services.InventoryService` | 14050 / 148432819, 1a3a8c88c96b | 15414 / 1794173110, a8446e8c034e |
| `Server.Services.PlayerDataService` | 18851 / 103043271, ce7f0e824f6b | 19029 / 426803773, 430bf398d1f0 |
| `Server` (init) | 3859 / 86410549, 739d190b1f04 | 4162 / 1669860138, d38f4833b8bc |
| `Shared.Config.Achievements` | 13660 / 2064632405, a0d322acab76 | 14467 / 1784897087, 128419401e19 |
| `Shared.Config.Levels` | 6595 / 1262225205, 1b4a9e104fed | 7499 / 2036460786, 54dedee43426 |
| `Shared.Net` | 19195 / 377580162, a6cdb76c2d72 | 20076 / 724053819, 9c0bc9e20c48 |
| `Shared.Util.AchievementLogic` | 9526 / 1439727200, d1906624104b | 10205 / 698009681, be02b1547cb9 |
| `Shared.Util.HomeLayout` | 5746 / 1048241796, e19febbfd34c | 7339 / 868010552, 9f445772bb9b |
| `Client.Controllers.InteriorController` | 14140 / 949403692, de2e0b9c0b37 | 23957 / 1942949974, 143d99de16a1 |
| `Shared.Util.InteriorLayout` | 49220 / 288556616, 777fffe86e4c | 50070 / 439490248, 91ecb5a1fffa |
| `Shared.Util.InteriorRecord` | 11871 / 1939307600, 40a4afc04ef3 | 13292 / 1476434493, 3c0ead22f5b8 |

| New module | Main |
|---|---|
| `Client.Controllers.HomesApp` | 69437 / 1792338531, 4a7c312f92d2 |
| `Client.Phone.FloorPlan` | 13453 / 308341874, 25d1c6d5acd2 |
| `Client.Phone.HomeBars` | 11348 / 443077077, fafd20ec2810 |
| `Client.Phone.HomePictures` | 14616 / 1145772304, 4731bbc89825 |
| `Client.Phone.HomesView` | 39316 / 1657127479, 33689a197454 |
| `Shared.Config.Realty` | 2509 / 837793642, d2ce5b917705 |
| `Shared.Util.HomeBuying` | 24247 / 2080808715, 788ac5e6f5f4 |
| `Server.Data.HomeSave` | 26173 / 1296415913, 74eac7329b14 |
| `Server.Services.HomeBuyingService` | 12686 / 1515139608, 1ec969dc6083 |
| `Shared.Config.Homes` | 7762 / 2061975989, 6224be6a2a61 |
| `Server.Services.InteriorService` | 7644 / 1253272339, b30d09bd89d2 |

| Also in this turn, though not home buying's | Studio now | Main |
|---|---|---|
| `Client.Controllers.UnlockController` | 31780 / 1435048430, 03ded99c1610 | 32346 / 1023707181, 4d12daa1a37c |
| `Client.Controllers.CertificateController` | 14156 / 2082904251, 3b70e4920b09 | 14391 / 474080983, 179e2f14ab9c |

- **Those two** (Department 12, found by QA; into Studio with this turn, Executive Development, 2026-12-31): the level-up card and the certificate take no taps for their first 0.8 seconds, so a tap
  meant for a call that has just gone doesn't close them unread. They have no switch, and they stay out of every save before this turn, as the 22 do. Read them in Studio first, too.
- `Phone.Kit` and `CallService`, in earlier lists, are the same in Studio and on main now. They're not part of the turn.
- **`PhoneController` on main has one change that isn't home buying's** (2026-12-31): on the smallest phone held upright, a whole property's total of $1,000 and more fits on the call's card
  (Level 16's field, $1,320). Calls that are in the game today look the same. **It goes into Studio with whichever turn comes first, this one or Level 16's:** the two have separate switches
  (Executive Development, 2026-12-31). In this turn it comes with main's file. If Level 16's turn is first, Studio gets its own copy with the same change, from branch `phone/call-total-studio`
  (439c3de8, not for main): 116225 / 1805079884, 66702b610690. That is then the "Studio now" figure in the table.
- **And a second one** (Department 12, asked for by Executive Development, 2026-12-31): when a call comes up, the phone's screen takes no taps for its first half second. On a phone, Decline and Answer
  stand where the level-up card's Continue does, so a call that began just before a tap could be declined or answered by accident. Every call on the phone is covered: a customer's, Mr. Lockwood's, and
  one that brings the phone up as the player gets out of a vehicle. How long it rings, and the strip over the road, are as they were.
- **`ShopApps` and `Phone.ShopView` stay out of every save before this turn** (Executive Development, 2026-12-31), and so do the three interior modules and `InteriorService`. Anyone syncing from main leaves all 22 as they are in Studio, and adds no new module.
- **A live fix to one of the 22 before this turn** starts from Studio's text and goes to main in the same commit, with both its figures in this table. Executive Development is told first;
  for `PhoneController`, Transportation & Logistics too.
- **Interior Design's part is on main since 0e591d1e** (2026-12-31, Executive Development's yes; 856 of 856 tests, interiors 11,522 of 11,522). Everything new in it waits for the owners' switch
  (`ownersOn`), so it stays off with the homes. Its three modules are in the first table, `InteriorService` in the second, and `Server` (init)'s main figure has its one line. They go into
  Studio in this turn, never before; the save notes list them under "KEEP OUT OF THE NEXT SAVE".

**The order**
1. In Edit: read the 22 and compare. Then write the shared modules, the server's, the phone's, and `Server` (init) and `PhoneController` last. Read everything back.
2. A Play with the switch off: the Home app, Shopping's Buy bar and its purchase card, a customer's call, and the strip at the wheel are as they were.
   - The level-up card after a call, on the phone view held sideways. A card up (a new save at `SetLevel` 10, `ClearUnlocks`, close its card, then `SetLevel` 14), a call that rings out, and a tap
     where Decline was as soon as the phone goes down: the card stays. A second later Continue closes it. Then the same with Decline tapped twice quickly, and with Answer tapped twice.
   - A call that starts under a finger, on the phone view held sideways: a level-up card up, a call made to ring (`RingNow`), and a tap on Continue's place at once. The call goes on ringing, neither
     answered nor declined, and the card is still there after it. A second later Answer works. The same with a call that starts while an app is open.
   - Two of Transportation & Logistics', on the phone view: at the wheel, a call rings and a tap on the strip's Answer straight away answers at once. Then one rings at the wheel and the player gets out: the
     phone comes up, a tap in the first moment does nothing, and the next one answers.
3. A Play with the switch on (in Play only), on three screens (a phone upright, a phone sideways, a computer):
   - Mr. Lockwood's call; the same while getting into the pickup, and into the forklift;
   - a condo from Find a Home to the key, Bring it, Live here, the design visit; the medal is announced once;
   - a metal finish bought, Silver put back, the bought one used again for nothing;
   - try a look at home, then visit a home for sale, then go back home.
4. **The way back:** the 22 texts as they were before the turn, and the new modules out. With the switch off, the only thing the new code does to a save is add four empty parts
   to its `Homes` (`Owned`, `Interiors`, `Visit`, `Calls`); today's code leaves them alone.

## 6. From choosing a condo to living in it: what's still missing (2026-12-31)

| Step | On the phone | Still missing, and whose |
|---|---|---|
| His call | done | |
| The way to his desk | done; until the desk is linked it says where he is | the desk's place, `desk()`: Gameplay |
| At his desk | done: Find a Home | him sitting there, the talk, and `OpenHome("find")`: Gameplay. **Julie hasn't seen his 3D look, or Ms. Costa's** |
| Looking round | done: they walk there, and the bar waits until they're inside | `visit()` and `leave()`, the door and the lights: Gameplay with Residential |
| Buying, the key, moving in | done | trading in stays off until Julie decides; it opens without it |
| Its inside | done: a try shows on its own walls once `paint` is linked | Interior Design's branch (section 5) |
| The design visit | done | Ms. Costa at her desk, `OpenHome("designer")`: Gameplay |
| Metal finishes | done | nothing |
| Furniture | done for the condo's nine places | the wardrobe, the chest and the dressing table aren't on sale yet |
| Decorations | done; Condo A2 says it has no places for them yet | Julie picks the places in person ([FLAT_A_MORE_PLACES.md](../world/FLAT_A_MORE_PLACES.md)) |
| Living there | done: Live here, Go there | the doors, and starting the game at home: Gameplay with Residential |
| The homes' pictures | drawings | photos, once the first condo is furnished: an exact list for Julie first |

**Found in this check**

1. **31 of the 46 home pieces on sale have no place in Condo A2:** every rug, armchair, bookshelf, floor lamp and coffee table, and all the decorations. Shopping didn't say so. Its
   **Preview in your home** did nothing for them, and after paying it said "Your walls are full" or "Put it in place from the Home app". It says so now (main, 2026-12-31): with
   the switch off Shopping is as it is today. If Julie picks the six decoration places and the first six places Residential suggests, only the coffee tables are left (and the
   small table pieces: their place is the chest of drawers' top. It shows once the chest is on sale and the layouts know a place that stands on another piece, `Config/Homes`, Gameplay's).
2. **Other players' cards** (Gameplay's `PlayerCardService`): somebody living in a condo would still show "Maplewood Apts 1A". The plan says nobody sees who lives where.
3. **The Level 16 card says nothing about homes.** They'd open without a word until Mr. Lockwood calls, and he only calls a player who has the money.

**Words waiting for Julie's yes**

| Where | The words |
|---|---|
| Shopping, on the piece's page and its purchase card, before paying | "Condo A2 has no place for this. It would go to your storage." (on the bigger phone held sideways, the first sentence only) |
| Shopping, after paying | "Condo A2 has no place for it, so it's in storage." |
| Another player's card, beside Home | the kind of home only: "Condo", "Townhome" or "House" |
| The Level 16 card, a line of its own | "Condos for sale", with "Find a Home, in the Home app" |

The first two are on main and can still change; the last two aren't built. Homes don't open before Julie has answered (Executive Development, 2026-12-31).

**Tested together, off Studio:** main with all of the above and Interior Design's branch, in one copy. Switch off: every test passes. Switch on: all pass but the two that are there to
say it must stay off until Level 16. **Not tested: in Studio, on the three screens, or on a real phone.**
