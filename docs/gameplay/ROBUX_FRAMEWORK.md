# Robux framework (Milestone 10.5, 2026-12-13)

These are written rules only. **Nothing is sold in Milestone 10.** Final decisions come near public
launch, once Levels 1–30 are structurally complete (Milestone 10 approval, section 6).

## 1. Direction

- **Cosmetic first.** Robux buys looks and personal style.
- **The architecture isn't locked to cosmetics.** It can carry other product types later, after
  review.
- **Never:**
  - paid random rewards (crates, spins, luck boosts);
  - high-paying assignments, certifications or districts locked behind Robux;
  - anything a player *needs* to progress.
- **Live purchases:** none in Milestone 10.

## 2. Possible products (all Proposed)

| Product | Example | Roblox product type | Fits the game as |
|---|---|---|---|
| Premium clothing and accessories | A designer Threads line | Developer product per item | Items with `currency = "Robux"` in Config/Lifestyle |
| Premium Home Design Kits (**Confirmed** future feature, 2026-12-15) | A complete interior for one property model: walls, floors, kitchen, bath, furniture, lighting, decor | Developer product per collection, recorded once in the save | A Design Collections section in the Home app ([MASTER_DEVELOPMENT_ROADMAP.md](../world/MASTER_DEVELOPMENT_ROADMAP.md), section 8) |
| Vehicle skins and customization | Bicycle paint and baskets; later car wraps | Developer product | A look option on Config/Vehicles entries |
| Phone personalization (ringtones first, 2026-12-15) | Ringtones; later cases, wallpapers, notification sounds, themes | Developer product per item, alongside free and cash ones | One personalization catalog ([MASTER_DEVELOPMENT_ROADMAP.md](../world/MASTER_DEVELOPMENT_ROADMAP.md), section 8) |
| Business branding | A logo, van livery and sign style (Westbridge) | Developer product | A business's look fields |
| Architectural styles | A premium exterior for your own property (Westbridge and later) | Developer product | A property's style option |
| Outfit and customization slots | More saved outfits | Developer product (one-off) | Wardrobe outfit slots |
| Profile customization | A profile banner or frame | Developer product | PublicProfile look fields (never stats) |

**Deferred for future review** (not to be built without a separate decision):
- buying in-game cash;
- VIP memberships;
- convenience products;
- other opportunities.

Each would need its own review against the rules below, especially the progression rule.

## 3. Rules every product must pass

1. **Progress isn't for sale.** Robux never changes pay, XP, skill XP, levels, courses,
   certifications, reputation, stars, leaderboards, Weekly Goals or the Featured Skill.
2. **Cash items stay buyable with cash.** A Robux item is a cosmetic alternative, never a better
   version of a cash item.
3. **No paid randomness.** Every product shows exactly what you get. This also avoids
   PolicyService's paid-random-item restrictions altogether.
4. **Clear prices, no pressure.** No countdown timers and no "last chance" bundles aimed at
   children. Seasonal items can return.
5. **Nothing a player owns is ever taken away,** and a purchase is restored if a save is restored.
6. **Privacy.** Purchases are never shown to other players unless the item itself is worn or
   placed.

## 4. What's already in place

- Shop items carry a `currency` field ("Cash" or "Robux"):
  - Config/Items;
  - Config/Lifestyle;
  - Data/Inventory.
- The server already **refuses to sell a Robux item for cash** (`Inventory`: `currency == "Robux"`
  can't be bought with cash).
- The Shopping app treats Robux items separately (`Items.isRobux`).
- No Robux items exist yet.

## 5. What purchases will need (when approved)

- **MarketplaceService:**
  - `PromptProductPurchase` from the Shopping app;
  - a server `ProcessReceipt` that grants each purchase **once**, keyed by the receipt's
    `PurchaseId`, inside the player's save, and returns `PurchaseGranted` only after the save
    change succeeds.
- **A purchase history in the save,** which restores items and answers support questions.
- **Analytics:** a Robux currency in AnalyticsService and the `Shop` sink. The 10.1 analytics
  design leaves room for it: under 5 currencies and under 20 transaction types.
- **Wording suitable for all ages,** with prices shown in Robux before the prompt.
- **A test that no Robux product touches progression** (rule 1), in the style of the analytics
  test.

## 6. Revenue that rewards a good game

**Premium Payouts:** Roblox pays for the time Premium members spend in the game. That rewards making
the game enjoyable, which fits "opportunity, not obligation". It needs no products and is already
on for any published game.
