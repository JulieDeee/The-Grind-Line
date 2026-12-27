# Home buying: what the phone asks and what the server answers (Gameplay, 2026-12-27)

**Status: written and tested on the branch `gameplay/home-buying`, repo only.** Nothing is in Studio. One switch opens it all,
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
  lockwood = { canCall = false } }         -- show "Call Mr. Lockwood": after a "Not now" or a missed call
```

- **Not enough cash, level too low, and what's left afterwards** are sums the page does itself from `cash`, `level`, `price` and `value`.
- **Trading in is built and stays off for players** (`Homes.TRADE_IN`) until Julie decides what a home gives back. Until then `trade` is always empty, so
  the page shows only the plain purchase. Asking for it anyway is refused with `NoTrade`.
- **A home can be traded in for a dearer one only:** offer it when its `value` is under the new home's `price`.
- **`value` is what the player gets back today.** It's the price they paid, for now. Please show `value` and don't write "the price you paid"
  or "it cost" on the page: Julie may let homes gain value.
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
| **`Look`** | `{ home, look, price }`: the whole home at once | `paid` |
| **`Visit`** | `{ home, room? }`: she's been met, and this room is done | |
| **`Answer`** | `{ group, answer }`: `"NotNow"` or `"Visit"`, to Mr. Lockwood's call | |

**Reasons:** `Closed`, `Busy`, `NotLoaded`, `Unknown`, `NotForSale`, `Owned`, `Level`, `Funds`, `Changed`, `NotYours`, `WorthMore` (the traded home is worth as much as
the new one, or more), `NoTrade` (trading in is still off), `Same` (that's what the room has already), `NotHere` (that floor doesn't suit the room, or the room goes with another).

- **With no gift, a look costs its rooms:** $50 for each room whose walls change and $100 for each whose floor changes, against what's there
  now. `InteriorRecord.lookCost(plan, record, look)` gives the number, so the phone and the server can't differ. In a plain condo A: Modern Comfort
  $200, Urban Living $450, Natural Retreat $450. **"Keep it plain" is free and sends nothing.** On the page, "Your gift, free" becomes
  the price.
- **Choosing a look replaces the rooms the player changed before.** The page should say so if there are any.
- **`from`:** please keep it while the "Moving in" page is open. If they tap **Live here** first, it still says where the furniture is.

## 4. `HomeUpdate`: what the player has

As today, plus `homes` while the switch is on:

```
{ current, spots, decor,                   -- as today: the home they live in
  homes = { [homeId] = {                   -- the studio and every home they own
      spots, decor,                        -- place id -> piece id
      look = "", changes = { ["Living.Walls"] = "PaintSage" },
      met = false, rooms = { Living = true },   -- the design visit: met her, and the rooms done
      price = 20000, boughtAt = 1798000000, value = 20000 } } }   -- not on the studio; no `value` while trading in is off
```

- **A place in a new home has its room in front:** `Living.Sofa`, `Bedroom1.Bed`. **A piece fits by the place's `kind`,** not its id. The studio's
  places have no `kind`; there the id is the kind.
- **`Homes.get(id)`** (`Config/Homes`) gives any home in the shape `Lifestyle.HOMES` has today: `name`, `address`, `district`, `spots` and `decor`, with `room`
  and `kind` on each place, living room first.

## 5. Furniture

- **`HomeAction(action, placeId, itemId, homeId)`:** the new last value says which home. Without it, the one they live in, as today. A piece that had to come
  from another home answers `from = homeId`.
- **`BuyItem(itemId, { have, home, place })`:** `have` is how many the page showed as owned (`0` for none). With it, a second sofa can be bought.
  `home` and `place` put it there. Without the second value it works as today: one of each, in the home they live in.
- **How many they own:** `count` on the item in the inventory; missing means 1.
- **`placed = false`:** every place for it was taken, so it's in storage.

## 6. Left for later, on purpose

- **Mr. Lockwood's call, his desk, visiting, the door and starting the game at home** need the map, so they come in Studio turns. The rule for when he
  calls is written and tested here.
- **Homes gaining value, and selling a home:** Julie is thinking about both. The amount is one function (`HomeSave.tradeInValue`), and the save keeps
  the price, the date and the player's level for every home bought.
