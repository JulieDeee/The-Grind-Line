# Home buying: what the phone asks and what the server answers (Gameplay, 2026-12-27)

**Status: on main since 2026-12-27 (bfa2f45), repo only, switched off.** Nothing is in Studio. One switch opens it all,
`Levels.HOMES_FOR_SALE`, off until Level 16. While it's off, `GetHomeMarket` answers `{ open = false }`, every request below is refused
with `Closed`, and the Home app gets exactly what it gets today.

What's saved and why is in [HOME_BUYING_SAVE_AND_STEPS.md](../world/HOME_BUYING_SAVE_AND_STEPS.md). This page is the agreement between
Gameplay and Department 12. Julie's answers of 2026-12-27 are in it: **no welcome gift**, and **the trade-in's amount may change later**.

## 1. The rules for every request

- **The phone sends ids and the numbers it showed, never what something should cost.** If a number has changed, the server refuses
  with `Changed`, takes nothing, and the page asks again.
- **Every refusal has a `reason` and a ready line in `message`.** The page can show the line as it is.
- **Tapping twice pays once.** The second tap is refused and nothing is taken.
- **After every change** the server sends `HomeUpdate`, `BankHistory` and the cash, as today. A page redraws from those.
- **Money the player gets back for a home is never earnings.** It's a line of its own in the Wallet and doesn't count on the profile.

## 2. `GetHomeMarket()`: Find a Home, one home, and buying

```
{ open = true,
  level = 16, cash = 24300,
  current = "Studio1A",                    -- the home shown as "You live here"
  homes = {                                -- in the order to show them: the quietest addresses first in each kind
    { id = "LindenApartmentsA2", kind = "CondoA", group = "Condo",
      name = "Condo A2", place = "Linden Court Apartments", floor = "2nd floor", district = "Westbridge",
      level = 16, price = 20000,
      owned = false,
      quiet = true,                        -- nobody else on this server owns it. Never who
      fits = 5, pieces = 10 },             -- "5 of your 10 fit here"
  },
  later = { { group = "Townhome", level = 18 }, { group = "House", level = 20 } },
  missing = { { kind = "Bed", price = 250 }, { kind = "Sofa", price = 200 } },   -- only those they don't own
  trade = {                                -- the homes the player could trade in, dearest first. Empty: don't offer it
    { id = "LindenApartmentsA2", name = "Condo A2", value = 20000 } },
  lockwood = { canCall = false, group = nil } }   -- show "Call Mr. Lockwood" (after a "Not now" or a missed call), and about which kind
```

- **Not enough cash, level too low, and what's left afterwards** are sums the page does itself from `cash`, `level`, `price` and `value`.
- **Trading in is built and stays off for players** (`Homes.TRADE_IN`) until Julie decides what a home gives back. Until then `trade` is always empty, so
  the page shows only the plain purchase. Asking for it anyway is refused with `NoTrade`.
- **A home can be traded in for a dearer one only:** offer it when its `value` is under the new home's `price`.
- **`value` is what the player gets back today.** It's the price they paid, for now. Please show `value` and don't write "the price you paid"
  or "it cost" on the page: Julie may let homes gain value.
- **`fits` of `pieces`** counts the furniture in the home they live in and in storage. What stands in a third home isn't counted, because "Bring it" never takes it.
- **A home shows up only once its inside is ready,** so the list starts with condos A2 to A5. The others come with no change to the phone.
- **The floor plan and rooms** come from `Config/HomePlans`, as in your drawings.

## 3. `HomeDeal(action, request)`: everything that changes something

Every answer is `{ ok, reason?, message? }`, and what the table adds.

| Action | `request` | A yes also carries |
|---|---|---|
| **`Buy`** | `{ home, price }`, and to trade one in `{ trade, value }` too | `paid`, `value`, `from` (the home to bring furniture from, or none), `fits`, `pieces`, `medal` (true if they just earned First Home) |
| **`Bring`** | `{ home, from }`: `from` as `Buy` gave it | `moved`, `pieces` |
| **`Live`** | `{ home }`: a home they own, or `"Studio1A"` | |
| **`Finish`** | `{ home, room, group, finish, price }`: `group` is `"Walls"` or `"Floor"` | `paid` |
| **`Metal`** | `{ home, room, finish, price }`: a kitchen's or a bathroom's metal, `"Silver"`, `"Chrome"` or `"Gold"` (2026-12-28) | `paid` |
| **`Look`** | `{ home, look, price }`: the whole home at once | `paid` |
| **`Visit`** | `{ home, room? }`: she's been met, and this room is done | |
| **`Answer`** | `{ group, answer }`: `"Heard"`, then `"NotNow"` or `"Visit"`, to Mr. Lockwood's call (section 6) | |

**Reasons:** `Closed`, `Busy`, `NotLoaded`, `Unknown`, `NotForSale`, `Owned`, `Level`, `Funds`, `Changed`, `NotYours`, `WorthMore` (the traded home is worth as much as
the new one, or more), `NoTrade` (trading in is still off), `Same` (that's what the room has already), `NotHere` (that floor doesn't suit the room, or the room goes with another).

- **With no gift, a look costs its rooms:** $50 for each room whose walls change and $100 for each whose floor changes, against what's there
  now. `InteriorRecord.lookCost(plan, record, look)` gives the number, so the phone and the server can't differ. In a plain condo A: Modern Comfort
  $200, Urban Living $450, Natural Retreat $450. **"Keep it plain" is free and sends nothing.** On the page, "Your gift, free" becomes
  the price.
- **Choosing a look replaces the rooms the player changed before.** The page should say so if there are any.
- **The metal finishes** (Julie, 2026-12-28; `Interiors.METAL_PRICES`, game cash only): kitchen chrome $100, gold $250; bathroom chrome $50, gold $100;
  silver comes with every home. **A finish is paid for once in each home and room, and stays that home's.** Going back to one, or to silver, is
  free, and the page sends `price = 0`. Painting a room or choosing a look never changes the metal or what's been bought.
  - `InteriorRecord.checkMetal(plan, record, room, finish)` gives the price to show, 0 for one they have; `metalFor(room, record)` says which one shows.
  - `Interiors.metalRow(room.uses)` says whether a room has one. In a condo that's `Living` (its kitchen) and `Bathroom`.
  - **For the pages that say "the rooms you changed":** `changes` now holds the metal too, as `"Living.Metal"`. That isn't a room a look replaces.
  - Not built yet: the page itself (Department 12), and what a finish counts for in a trade-in (Julie's, with the rest of trading in).
- **`from`:** please keep it while the "Moving in" page is open. If they tap **Live here** first, it still says where the furniture is.

## 4. `HomeUpdate`: what the player has

As today, plus `homes` while the switch is on:

```
{ current, spots, decor,                   -- as today: the home they live in
  homes = { [homeId] = {                   -- the studio and every home they own
      spots, decor,                        -- place id -> piece id
      look = "", changes = { ["Living.Walls"] = "PaintSage", ["Living.Metal"] = "Gold" },
      bought = { ["Living.Metal.Gold"] = true },   -- the metal finishes that are this home's already
      met = false, rooms = { Living = true },   -- the design visit: met her, and the rooms done
      price = 20000, boughtAt = 1798000000, value = 20000 } } }   -- not on the studio; no `value` while trading in is off
```

- **A place in a new home has its room in front:** `Living.Sofa`, `Bedroom1.Bed`. **A piece fits by the place's `kind`,** not its id. The studio's
  places have no `kind`; there the id is the kind.
- **`Homes.get(id)`** (`Config/Homes`) gives any home in the shape `Lifestyle.HOMES` has today: `name`, `address`, `district`, `spots` and `decor`, with `room`
  and `kind` on each place, living room first.

**For the inside (Interior Design), 2026-12-27:**
- On the player's screen, `HomeController.near()` gives the bought homes drawn now: those within 140 studs, until 170, the two
  nearest at most. `HomeController.onNear(fn)` tells when they change. The furniture and the inside are drawn in the same homes.
- On the server, `HomeService.homesOf(player)` gives the homes they've bought, never the studio. It's empty while homes aren't for sale.

## 5. Furniture

- **`HomeAction(action, placeId, itemId, homeId)`:** the new last value says which home. Without it, the one they live in, as today. A piece that had to come
  from another home answers `from = homeId`.
- **`BuyItem(itemId, { have, home, place })`:** `have` is how many the page showed as owned (`0` for none). With it, a second sofa can be bought.
  `home` and `place` put it there. Without the second value it works as today: one of each, in the home they live in.
- **How many they own:** `count` on the item in the inventory; missing means 1.
- **`placed = false`:** every place for it was taken, so it's in storage.

**On the player's own screen (`HomeController`),** each with a home's id or, without one, the home they live in: `homePosition(homeId?)`, `isHome(homeId?)`,
`placeFor(itemId, homeId?)`, `preview(itemId, placeId?, homeId?)`. Interior Design's drawing reads a home's saved look from `interiorOf(homeId)`. Trying a look
before it's paid for is Interior Design's too: `InteriorController.tryInterior(homeId, record or nil)` (FLAT_A_INTERIOR.md). A bought home's furniture is drawn while the player is near it.

## 6. Mr. Lockwood's call

- **`HomeCall`** (server to phone): `{ group = "Condo", from = 20000, seconds = 12 }`, and `nil` when it's over, answered or not.
- **The phone says when it's on the screen:** `HomeDeal("Answer", { group, answer = "Heard" })`, once, as soon as the call shows. If the phone can't show it, it sends
  nothing.
- **Then the player's answer:** the same, with `"NotNow"` or `"Visit"`. The **Call Mr. Lockwood** button sends `"Visit"` (and no `"Heard"`).
- **When:** at the moment a job call would ring, so never during a job, an event or a course, never off duty, never at the wheel or on a bike, and never as the first call after joining. Job calls
  wait until he's done. A level-up card comes first.
- **Only a heard call counts** (Executive Development, 2026-12-27). Without `"Heard"`, nothing is saved and he uses up nothing: he tries again at the next free moment, after
  one job call has gone first.
- **Heard and not answered is a missed call,** not a no, and so is closing the game while it rings. He tries once more on another day.

## 7. What's built and tested

- **The rules:** `Data/HomeSave` (the save and every step), `Config/Homes` (the 28 homes, levels and prices), `Util/HomeLayout` (places by kind, more than one
  copy of a piece). **The service:** `HomeBuyingService`. `HomeService`, `InventoryService`, the save's template and the First Home medal are changed to fit.
- **Switched off, the Home app works as it does today:** compared with today's code over 48,000 steps, on saves with missing, wrong and doubled pieces.
- **Switched on:** every step and refusal, a second tap on each paid step, broken requests, old saves, and 2,400 steps in random order. Nobody got richer, no piece
  stood twice, nobody lost a home. The call was tried with the game's real call service. **Not tested: in Studio, or on a phone.** Drawing furniture in
  more homes than one has only been read through, not seen.
- **Homes can't open by accident:** a test fails if the switch is on while the game's top level is under 16.
- **For Studio later:** `Config/HomePlans` is there already (Residential, main 05060bb), and so is the home fix.

## 8. Homes gaining value: a check of one idea (nothing is built)

**Executive Development's idea:** 5% of the price for each level gained while owning, 25% at most. **It doesn't break the savings table, and nobody can farm it, also with several homes.**

| On reaching | Today's rule | With 5% a level |
|---|---|---|
| **18**, flat to townhome | every tool: $4,500 left. Low figure: $5,500 short | $6,500 left. $3,500 short |
| **20**, townhome to house | every tool: $1,500 left. Low figure: $8,500 short | $8,000 left. $2,000 short |

- **What it's worth to a player on the plan's path:** $6,500 by Level 20, a bit over an hour's play.
- **With several homes:** the most anyone could get out by Level 20 is about $10,000 to $12,000, with almost all their cash in homes at every level and nothing spent on furniture
  or the helper. That was worked out by trying every order of buying and trading, at $12,000 to $17,000 earned a level.
- **Why it can't be farmed:** only a new level adds value, and nobody can earn a level twice. The gain only comes back toward a dearer home.
- **At 25%, no home is worth as much as the next kind costs** ($25,000, $35,000 and $56,250, against $28,000, $45,000 and $80,000). So a step up is never refused.
- **A house's gain has nowhere to go yet:** there's no dearer home, and nothing can be sold.
- **If homes can be sold later, one rule is needed.** Otherwise a player buys homes just before a level and sells them just after, for 5% on all their cash each time. Not counting the
  first level after buying stops that. The save already has what it needs.

## 9. Left for later, on purpose

- **Mr. Lockwood's desk and the way to it, visiting a home, its door and starting the game at home** need the map, so they come in Studio turns.
- **A piece that stands on another** (a picture on the chest) needs its own rule: it goes away with the piece it stands on. No such place is on an approved drawing yet.
- **Metal finishes** (`docs/world/FLAT_A_INTERIOR.md` section 16; after version 156, not built here yet). Julie approved the prices on 2026-12-28 ("Yes, use
  them"), game cash only: silver included; kitchen chrome $100, gold $250; bathroom chrome $50, gold $100. Whether a finish counts in a trade-in stays open
  with the rest of trade-in. Three changes in `HomeSave`:
  1. **`recordOf` must keep `Bought`.** Today it hands on only `Look` and `Changes`, so painting a room would save the record without the finishes
     bought for that home. `withChange` keeps them, but never gets them. Read it with `InteriorRecord.boughtOf(record)`: it copies only text keys that
     are true, and gives an empty table for a missing or broken one (Interior Design).
  2. **`HomeSave.look` saves `withLook(record, look)`,** not a new record with empty `Changes`.
  3. **A new step, `HomeDeal` "Metal"** with `{ home, room, finish, price }`: `checkMetal`, then the price and the cash, then `withMetal`. It answers as
     "Finish" does ("NotYours", "NotHere", "Same", "Changed", "Funds"). `HomeSave.view` sends `bought` next to `changes`, left out when there's nothing.
- **Homes gaining value, and selling a home:** Julie is thinking about both. The amount is one function (`HomeSave.tradeInValue`), and the save keeps
  the price, the date and the player's level for every home bought.
