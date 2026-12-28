# The home buying pages on the phone (Department 12, 2026-12-27)

**Status: on main, repo only, switched off.** Nothing is in Studio. The pages are the ones
Julie approved on 2026-12-27, with her changes from the same day: no welcome gift, the trade-in's amount open, no selling page.

One switch opens everything: `Levels.HOMES_FOR_SALE` (Gameplay's). While it's off, the Home app is today's, no bar or call exists, and nothing is
asked of the server. What the server answers is in [HOME_BUYING_SERVER.md](HOME_BUYING_SERVER.md).

**In Studio:** these files go in together with the server part's 18 (HOME_BUYING_SERVER.md), in one turn.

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
- **The metal finish (2026-12-28; not used until Julie has said yes to its pictures).** A room with a kitchen or a bathroom has a third choice after the walls and the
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

Changed: `HomeApp` (hands over to `HomesApp` while the switch is on), `PhoneController` (below), `ShopApps.count`, `Kit.sheet` (beside the rail; an outlined second
button), `ActionBar.open` (a light bar; Shopping's is as it was).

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
- The phone sends `HomeDeal("Answer", { group, answer = "Heard" })` once, when his call is first on the screen (Gameplay's section 6).
- Seven more things in what `HomeApp.init` gets, and `HomeApp.phoneMoved()` when the phone goes up or down.

**Whoever builds the visits and the rooms: `HomesApp.setWorld({ ... })`.** Each part is optional, and its button isn't there until it's given:

| Part | What it does | Who | Without it |
|---|---|---|---|
| `visit(homeId): boolean` | goes to look round a home for sale | Gameplay | no **Visit**, and **Buy** is the main button |
| `leave()` | back from that | Gameplay | the bar just closes |
| `desk(): Vector3?` | where Mr. Lockwood sits | Gameplay | a line says where he is; no **Call Mr. Lockwood** |
| `paint(homeId, record?)` | shows paint and floors on the home's own walls; `nil` ends it | Interior Design (`InteriorController.tryInterior`) | colors and looks show as pictures on the phone |

`at`, `inside` and `piece` are linked to `HomeController` already.

**Residential.** The plan's numbers, rooms and places are read from `Config/HomePlans`. A decoration place still marked `proposed` doesn't show; a home with none says "Condo A2 has
no places for decorations yet."

## 4. Tested

- `tests/homepages.luau`, on the real `HomeService`, `HomeBuyingService`, `HomeSave` and `InventoryService`: every page's words and requests, not enough money, a price that
  changed, a lost answer, a second tap, both ways to buy a second home, walking out, furniture moved and bought twice, his call in every case, Back, and a phone that turns.
- The metal finish on the same server code: the exact requests, paid once, back for nothing, kitchen and bathroom apart, not enough money, under a look, none in a bedroom.
- Every page, the bars and the call drawn from the code on seven phone sizes and five screens, measured (no text cut off) and compared with the approved pictures.
  The metal finish too, and on an iPhone 7 held upright.
- `PhoneController`'s own part, run from its source with stand-ins: his call at the wheel, on a bike, and with a customer's call coming in.
- **Not tested: in Studio, or on a real phone.**

## 5. Studio, when its turn comes

After Gameplay's and Residential's files: `Config/Realty`, `Util/HomeBuying`, `Phone/HomePictures`, `Phone/FloorPlan`, `Phone/HomesView`, `Phone/HomeBars`, `Controllers/HomesApp` are new;
`HomeApp`, `PhoneController`, `ShopApps`, `Phone/Kit`, `Phone/ActionBar` change. With the switch off, check the Home app and Shopping's Buy bar are as before. Then on, in Play only.

**Still drawn, not photographed:** the pictures of the homes. Photos need Julie's yes to an exact list of files first.
