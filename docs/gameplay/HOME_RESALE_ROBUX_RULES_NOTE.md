# Selling a home: what Roblox's rules allow (note)

Marketing & Monetization, 2026-12-27, at Executive Development's request. **Reading only: nothing to build.**
- No product, price or Creator Hub change.
- Homes are game cash only for now, as approved today (`docs/world/HOME_BUYING_PLAN.md`, section 9).

**Julie, verbatim (2026-12-27):** "i was thinking maybe down the line they could sell there homes for cash or robux and they
would get a portion of the money".

---

## The short answer

- **Robux back: not possible.** Roblox gives a game no way to pay its own Robux to a player. Group payouts are only for paying
  people who helped make the game.
- **One player selling to another for Robux** has one official route, Robux transfers. It doesn't fit our homes, and it would
  go against our own Robux rules.
- **A home bought with Robux, sold back for cash:** Roblox doesn't forbid it, but our own rules do. Homes stay cash only.
- **Selling a home back to Lakewalk Realty for part of its price in cash is fine.** I suggest **half of what the player paid.**

---

## 1. Paying Robux to a player who sells something

**From the game itself: no.** None of Roblox's official pages offers a way for a game to pay out its own Robux to a player.
- **Group payouts** move a group's Robux to people. The Community Standards count using them for anything other than paying
  for collaborative content development as fraud. So they can't pay players for selling a home.
- **No Robux prizes.** The Community Standards also bar Robux, or anything of real money value, as a contest prize or in any
  gambling.
- **The Terms of Use** say Robux can't be "returned", or transferred for value except as Roblox's Terms allow (from search
  results; see below).

**From one player to another: one official route, Robux transfers.**
- A Roblox Plus subscriber sends 10 to 500 Robux a time to another user. **The game keeps 10% and the receiver gets 90%.** The
  game may give items or perks once a transfer's receipt is processed.
- **Limits:** only Plus subscribers can send. Transfers are "subject to age restrictions and parental consent", but the pages
  give no ages or countries. Robux received this way can't be cashed out through DevEx.
- **Trading paid items:** if players can trade items bought with Robux, the Community Standards require PolicyService's
  `IsPaidItemTradingAllowed` check. Some countries' laws don't allow it.

**Why it doesn't fit our homes:**
- **A home isn't one of a kind.** Any number of players can own the same address (plan, section 3). A buyer could get the same
  home from Lakewalk Realty for cash, so a player-to-player sale has nothing to sell.
- **It would sell game cash for Robux.** A home is worth $20,000 to $80,000 of game cash, so it would let players buy their way
  ahead. That breaks rule 1, "Progress isn't for sale", and the plan's "Cash only".
- **Only Plus subscribers could buy,** and age and parental rules apply. That leaves room for disputes and scams.

---

## 2. Buying a home for Robux and getting game cash back

**Roblox: I found no rule against it.** Selling game cash for Robux is a normal use of developer products. Two of Roblox's rules
would apply:
- the game can't hand Robux back. Anything it gives back is game cash;
- once sold, what was bought can't be taken away without proper notice (the Community Standards' fraud rule).

**Our own rules say no:**
- a Robux price for a home breaks the plan's "Cash only" and the Robux framework's rule 1;
- cash back for a Robux home would sell game cash for Robux, which the framework defers.

---

## 3. Selling a home back for cash: half of what was paid

**Recommended:** Lakewalk Realty buys any home back for **half of what that player paid for it, in game cash.**

**Why half:**
- **It's never better than the trade-in.** Moving up, the trade-in gives back everything. Selling gives back half, so a player
  moving up always trades in.
- **It can't make money.** The game remembers what each player paid, so later price changes don't count. Every sale returns
  less than was paid, and buying and selling over and over only loses money. Nobody can resell a home to another player, and
  any number of players can own the same address, so there's no scarcity or market.
- **It's a real choice, with a cost.** A player who needs cash at Level 17, for the helper or a business, can sell their flat
  for $10,000. It's not a free place to keep savings.
- **It's easy to say:** "Lakewalk Realty will buy it back for half what you paid."

**Examples:**

| Home | Paid | Sold back for |
|---|---|---|
| Smaller flat | $20,000 | $10,000 |
| Bigger flat | $28,000 | $14,000 |
| Townhome, after trading in the smaller flat | $45,000 ($20,000 trade-in + $25,000 cash) | $22,500 |
| House | $80,000 | $40,000 |

**What a sale doesn't change:**
- the player's furniture is theirs and goes back to the studio. It's never sold with the home;
- paint and floors stay with the home and aren't paid back;
- the welcome gift isn't paid back;
- the First Home medal stays;
- the studio stays free, so a player who sells the home they live in moves back there.

**Any share below everything paid** meets both tests: never better than the trade-in, and can't make money. Half is the one I'd
pick, because it's a clear cost and easy to explain. Above about three quarters, owning a home and selling it costs too little
to feel like a decision.

---

## What I couldn't confirm

- **Terms of Use and the Trading System help pages:** both refused automated reading (HTTP 403). The Terms wording above comes
  from search results of the Terms page, not from reading it in full.
- **The group payouts page:** not found among the official pages read. The rule above comes from the Community Standards.
- **`IsPaidItemTradingAllowed`:** the Community Standards require it, but the PolicyService page doesn't describe it.
- **Robux transfers:** the pages name no ages, countries or daily limits, and say nothing on whether a transfer may pay one
  player for an item from another.

All of this is read again before anything is built, as Julie asked for every launch action.

## Sources (read 2026-12-27)

- [Community Standards](https://about.roblox.com/community-standards): Roblox Economy (Paid Item Trading, Soliciting Donations),
  Fraud (group payouts, removing functionality), gambling and prizes
- [Robux transfers](https://create.roblox.com/docs/production/monetization/robux-transfers)
- [Roblox Plus](https://create.roblox.com/docs/production/monetization/roblox-plus)
- [Marketplace fees and commissions](https://create.roblox.com/docs/marketplace/marketplace-fees-and-commissions): only
  Roblox-created Limiteds can be traded; avatar items sold in a game earn the game 40%
- [Developer products](https://create.roblox.com/docs/production/monetization/developer-products) and
  [Passes](https://create.roblox.com/docs/production/monetization/passes)
- [PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService)
- [Groups](https://create.roblox.com/docs/projects/groups) (payouts; from search results)
- [Roblox Terms of Use](https://en.help.roblox.com/hc/en-us/articles/115004647846-Roblox-Terms-of-Use) (from search results
  only; the page refused automated reading)
