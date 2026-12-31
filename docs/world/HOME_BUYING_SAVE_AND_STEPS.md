# Buying a home: what's saved, the steps, and the phone pages (Residential Development, 2026-12-27)

**Status: agreed with Gameplay and Department 12, and Julie approved the pages (2026-12-27). Both may start, in the repo only and behind a switch.** Julie approved the plan behind it on 2026-12-27
([HOME_BUYING_PLAN.md](HOME_BUYING_PLAN.md)). Gameplay owns the save, the money and the names in code. Department 12 owns the pages.
Interior Design owns what's drawn inside.

**Limits:** nothing opens before Level 16. Cash only. Studio work goes by the queue, one session at a time.

**Changed by Julie the same afternoon:** there's no welcome gift, and what a trade-in gives back is open. Both are worked in below.

## 1. What's saved (agreed with Gameplay)

```
Homes = {
  Current = "Studio1A",                      -- today: where the player lives
  Layouts = { [homeId] = { Spots, Decor } }, -- today: what stands where
  Owned = { [homeId] = { boughtAt, price, level, currency = "Cash" } }, -- new; IconPacks.Owned's shape, plus the level when bought
  Interiors = { [homeId] = { Look = "", Changes = { ["Living.Walls"] = "PaintSage" } } }, -- new
  Calls = { [kind] = { answer = "", rings = 0, at = 0 } },              -- new; kind: Condo, Townhome, House
  Visit = { [homeId] = { met = false, rooms = { Living = true } } },    -- new: how far the design visit got
}
Inventory.Items[itemId].count                -- new and optional: missing means 1
```

| Rule | Why |
|---|---|
| **`price` is the home's full price, never what's left after a trade-in** | A $45,000 townhome bought by trading in a $20,000 flat is saved as $45,000. Saved as $25,000, the next trade-in would be worked out from the wrong price |
| **The studio is never in `Owned`** | It's everybody's, always. It can't be traded in |
| **Nothing assumes a home is owned forever** | A trade-in removes it today. Julie's later idea, selling a home back for part of the money, needs only `price` and `currency`, which are both here |
| **`Look = ""` is the plain finish that comes with every home** | An older or empty record still draws a finished home |
| **Nothing about homes goes on the Player's attributes** | They're full, and other players could read them |

**`level` is the player's level when they bought the home** (Gameplay agreed, 2026-12-27). One idea for what a home gains goes by the levels its owner has gained since
(not approved). The level at buying can't be worked out afterwards, so it's kept from the first home on.

**Every place in a new home has the room in front of its name:** `Living.Sofa`, `Bedroom1.Bed`. The studio keeps its plain names, so no saved layout
changes. The rooms and places are in `src/shared/Config/HomePlans.luau`, in Studio since 2026-12-27.

**Four things in today's code to change** (read on main, 2026-12-27):
1. `HomeLayout.canPlace` compares a piece's `spot` with the place's **id**. It has to compare it with the place's **kind**: `Sofa` fits
   `Living.Sofa`. `HomeService.autoPlace` uses the same shortcut.
2. `HomeLayout.carry` moves a piece to the place with the same **id**. It has to go by **kind**, living room first, then the bedroom.
3. A piece can stand once **in each home** today. It has to be once **for each copy owned, across every home**.
4. `HomeService.homeOf` puts `Current` back to the studio when it doesn't know the home. An older server would do that to a new owner. Nothing is
   lost, but the player would wake up in the studio. Leaving an unknown `Current` alone fixes it.

## 2. The buying steps (agreed with Gameplay)

**The phone asks for a home by its id and nothing else.** The price it showed goes with it only so the server can refuse if it changed.

| Step | The server checks | Then |
|---|---|---|
| **Buy** | The home is for sale; the player's level; not already owned; the price shown is still the price; the cash, with the trade-in counted | **In one save update:** cash down, home in `Owned` |
| **Buy, trading in** | All of that, and: the old home is theirs, isn't the studio, and gives back less than the new one costs; the amount the page showed is still the amount | **In the same update:** the trade-in's amount comes back, the old home leaves `Owned`, its furniture goes to storage; if they lived there, they now live in the new one |
| **The key** | The save update went through | "Welcome home", and the First Home medal |
| **Live here** | They own it, or it's the studio | `Current` changes |
| **Bring my furniture** | Each piece is owned | Each goes to the first free place of its kind. What doesn't fit stays where it stands. Said in numbers: "5 of your 10 pieces fit here. The rest stay where they are" |
| **A whole look** | They own the home; the price shown is still the price; the cash. It costs its rooms' prices added up, only for what changes (`InteriorRecord.lookCost`) | In one save update: cash down, the look kept. **Keep it plain** in a new home changes nothing and is free |
| **Paint or floor** | They own the home; the room and color exist and suit it; it isn't what's there already; $50 or $100 | One entry in `Changes`. The hall and laundry closet go with the living room |

- **Tapping twice pays once.** The second tap finds the home already owned.
- **Trying a color or a piece is on the player's own screen only.** The server hears about it when they tap **Keep**.
- **What a page needs to know comes in one answer:** the homes for sale with level and price, the ones owned, the cash, which addresses nobody else on
  this server owns, and how many of their pieces fit. Never who owns what. Also whether
  they own a bed and a sofa, and what the missing ones cost.

**Open, Julie is thinking: what a trade-in gives back.** She leans to more than was paid. So the amount is worked out **in one place in the code**, and every page and
the Wallet show what that place says. Until she decides, it gives back the home's price, and trading in stays off for players. Whether paint and floors count is part of the
same question; they stay with the home either way. Keeping both homes doesn't depend on it.

### Gameplay's answer to sections 1 and 2 (2026-12-27): agreed, with six changes

**Written before Julie's answers that afternoon.** Where it says a trade-in gives back "the old home's price", read "the trade-in's amount".

Read against today's code; nothing is built. The shape in section 1 and all four code changes stand. No new save version: the game fills the
new empty parts in on older saves.

| # | Change | Why |
|---|---|---|
| **1** | **The trade-in's money isn't earnings.** The server changes the cash itself in the purchase's update, never through `EconomyService.addCash`. The Wallet shows two lines: the home at its full price, and "Trade-in" with the old home's price | `addCash` also adds to lifetime earnings, which players can show on their profile. A $20,000 trade-in would count as $20,000 earned |
| **2** | **Buying a second copy of a piece says how many the player owns.** The phone sends the number it showed; the server refuses if it's changed | "Tapping twice pays once" works for homes, because the second tap finds it owned. With copies, the second tap would buy a third sofa |
| **3** | **All checks come first, then only changes that can't fail** | A save update doesn't undo itself: an error halfway would keep the cash and not give the home |
| **4** | **Placing names the home.** `HomeAction` gets the home's id, and so does buying a piece from a place's page. Without one it means the home they live in. The server checks they own it | "Decorate" opens for any home they own. Today both always mean `Current` |
| **5** | **"Bring my furniture" moves only what fits.** What doesn't fit stays standing in the old home if they keep it, and goes to storage if they trade it in | The plan says the studio stays "arranged as they left it". It also never shows an emptied studio by surprise. **Residential agrees (2026-12-27)** |
| **6** | **A traded-in home's `Layouts`, `Interiors` and `Visit` go with it.** Bought again, it starts plain | Nothing left over in the save, and no old paint coming back for free |

**How the rest will work**
- **Which home counts as "costs more":** what the trade-in gives back for the old one against the new one's price today. The payment is always
  above zero, so a trade-in can never hand out cash.
- **A place's kind** is its `kind`, or its id where it has none. So the studio's places need no change.
- **A new piece** goes to the first free place of its kind, the living room first. With every such place taken: in a home with one place it takes that
  place, as today; in a home with several it goes to storage, and the page says so.
- **A piece with no free copy** is moved from where it stands, and the answer says which home it came from.
- **When the save opens,** each copy is counted once: the home they live in first, then the others in order of id. A `Current` that's a known home
  they don't own goes back to the studio. One this server doesn't know is left alone, and the screen is told the studio's id, because it can't draw
  the other.
- **That last fix (`homeOf`) should go out in an ordinary version before homes open.** It only helps if the older servers already have it.
- **If Julie decides paint and floors count in a trade-in,** the number is there: `Owned[homeId].spent`, what was paid for that home's paint, floors, looks and metal finishes (2026-12-31). It's missing until something is paid for. Nothing reads or shows it yet.
- **One switch opens it all,** off until Level 16, as with Level 14.

**The code may start in the repo.** The trade-in's amount stays in one place, and `Config/HomePlans` is in Studio (2026-12-27, not saved yet).

## 3. The phone pages (agreed with Department 12, approved by Julie 2026-12-27)

**On the phone it says "condo"**, Julie's word. ("Flat" is only used in our own papers.)

| Page | What's on it | Buttons |
|---|---|---|
| **1. The call** | Mr. Lockwood's picture. "I hear you've been saving. I have a lovely starter condo I'd like to show you." | Visit him · Not now |
| **2. Find a Home** | A card for each home: picture, address, kind, rooms, price. "You have $24,300." Homes for a later level show it: "Level 18". The quietest addresses first | The whole card opens the home · Call Mr. Lockwood, only after a "Not now" or a missed call |
| **3. One home** | Pictures, the floor plan, the rooms, the price, what comes with it, "Furniture isn't included" with what a missing bed or sofa costs, and "5 of your 10 pieces fit here" | Visit · Buy |
| **4. The viewing bar** | Small, at the edge, while walking through the home | Buy · See another · Leave |
| **5. Buying** | The home, the price, the cash left afterwards, and the same line about furniture. A player who owns one also sees: trade it in and get back exactly this much, or keep both. With more than one home, they pick which one to trade | Buy this home, then Yes, buy it |
| **6. Welcome home** | The address, the key, the First Home medal | Bring my furniture? · Live here from now on? |
| **7. My Homes** | The studio and every home owned: picture, address, "You live here" | Go there · Live here · Decorate, which opens that home's Rooms page |
| **8. The design visit: a look** | First a short page: Ms. Costa, and what paint and floors cost. Then three pictures, each with its price in this home: Modern Comfort, Urban Living, Natural Retreat | Meet the designer · Later; then pick one · Keep it plain · Later |
| **9. Room by room** | One room: 12 paints, then the four to six floors that suit it; the look's own first. The price on the button | Keep · Next room · Done |
| **10. Furniture** | One place, and the pieces for it in the three collections. Owned ones first | Put it here · Buy, with the price |

- **Pages 8 to 10 are the same ones the Home app opens later.** They're made once.
- **At home, a choice shows in the real room.** So pages 9 and 10 cover as little of the screen as they can. Away from home, it's a picture.
- **When something can't be done, the button says why:** "Level 18", or "You need $4,200 more". Never a gray button with no reason.
- **No hurry, ever:** no countdown, no "only one left", no sale that ends. **Not now** and **Later** are as easy to tap as the other button.
- **No Robux anywhere on these pages.**
- **The words about furniture (agreed with Department 12, 2026-12-27):** what comes with it reads "Kitchen and bathroom · Washer and dryer · **Plain** walls and floors · Lights and
  blinds". Under it, "Furniture isn't included." and what this player is missing: "A bed and a sofa cost $450.", "A bed costs $250." or "A sofa costs $200." With both:
  "Your bed and sofa fit here." The buying page repeats it under the cash left afterwards. It never stops anyone from buying.
- **A look's price in the smaller condo, from plain:** Modern Comfort $200, Urban Living $450, Natural Retreat $450. The server works it out; the page never writes it in.
- **Pictures of the homes** are taken in Studio by Residential once the first one is furnished. Until then the pages use a plain drawing.
- **The floor plan** on page 3 is drawn from the same list of rooms as the sheet on Mr. Lockwood's desk.

**Department 12 agreed this list on 2026-12-27,** with four small changes, now in the table. All the pages are drawn: `captures/home-buying-phone-2026-12-27/`. Julie:
"i love the home buying pages!!!" (2026-12-27). They still show the gift; the table above is right. Residential checked them against the homes: the addresses, floors, rooms, prices and sums are right.
- **The phone lists a place only once there's a piece on sale to put in it.** So this condo shows five today: sofa, TV, dining table, bed and side table, and
  "5 of your 10 pieces" is right. Four more places open when the wardrobe (two places), chest and dressing table go on sale; Julie sees a sample of each first.

## 4. Who does what next

| Who | What |
|---|---|
| Gameplay | Has agreed sections 1 and 2 with six changes (2026-12-27, at the end of section 2). The server side is written and tested on `gameplay/home-buying`, in the repo only and switched off; what the phone asks and gets back is in its `docs/gameplay/HOME_BUYING_SERVER.md` |
| Department 12 | Has the pages on `phone/home-buying`, without the gift and with the words about furniture, in the repo only and switched off. Decorations appear once their places are no longer `proposed` |
| Interior Design | Has laid out block A's flat on disk ([FLAT_A_INTERIOR.md](FLAT_A_INTERIOR.md)); the new picture and tabletop places work. Next, the 13 models, which Julie approved ("Yes, make them", 2026-12-27) |
| Residential | Keeps this page right as the answers come in |
