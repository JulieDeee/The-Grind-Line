# Referral-Exclusive Electric Scooter: marketing wording, buy-check and analytics

Marketing & Monetization, 2026-12-19. **Status: Drafts for Julie's approval.** Nothing is published.
Nothing has been made in Creator Hub, Studio or `src/`. This is section 5's Marketing work in
[REFERRAL_SCOOTER_PLAN.md](REFERRAL_SCOOTER_PLAN.md), plan proposals P12 and P13.

**Julie's C15:** no scooter discussions before January 9. So this is planning on disk only. Nothing
here asks a department for anything before then.

What it's based on:
- the plan (all of it, including Julie's further decisions C7–C15 and the "Referral" currency
  value Gameplay and Department 12 agreed);
- Roblox's referral system and invite prompt pages (create.roblox.com/docs, read 2026-12-19);
- `Config/Items`, `Config/Wallpapers`, `Config/Vehicles`, `Util/Unlocks`, `Util/Metrics`,
  `Data/Inventory`, the People app's invite button and `tests/run.luau` (all read only);
- the Robux framework, the roadmap's sections 8, 12 and 14, and the shared notes.

---

## In short

- **Every text below is a draft.** Each depends on Julie's answers to P1–P10. If an answer changes,
  section 1 says which texts change with it.
- **Two changes to P12's starting wording:**
  - The banner drops **"ride free"**. It reads as if the scooter were free for everyone, and "free"
    is the word scam ads use.
  - The friend's notification **doesn't mention the scooter.** The friend gets no gift (P10), so a
    mention could read as a promise.
- **A timing gap, now settled: Julie chose option A on 2026-12-19 (section 9).** Roblox's referral system only works once the
  game has been public for a day, so friends invited on launch day may not count. Recommendation:
  the scooter's referral screens switch on with the banner, the day after launch.
- **The buy-check (section 7):**
  - Nothing the players see today suggests the scooter can be bought.
  - The current item code has one trap. Today a price of 0 means free and owned by everyone, and
    it's labelled "Free". The agreed "Referral" currency value fixes this only if `isStandard`,
    `priceText` and `Inventory.buy` each check for it **before** their price-0 branch (7.2).
  - One test fixture names a $900 "Scooter".
- **The analytics funnel (section 8):** two funnels and five events, within the referral analytics
  Julie approved (C12). Sent to Gameplay on 2026-12-19. Gameplay confirms or changes it in its
  scooter spec, once the scooter's planning reopens (C15, C16).
- **Estimate:** 2 working days, as the plan says. About ½ day is done here on disk; 1½ days remain,
  once the scooter's planning reopens. Julie's Creator Hub time: **about 40 minutes** over three
  sittings (section 11).
- **Milestones, not dates** (Julie, 2026-12-19): each step below waits for the step or decision it
  depends on, and the launch-day steps count from the launch.

---

## 1. The facts every text must match

Roblox's one content rule for the banner: "make sure that the published banner accurately
describes the referral system you have implemented". So every text carries only these facts, in
these words. If Julie changes a rule, the texts in its row change too. Executive Development checks
the banner against this table before Julie publishes it (plan risk R6).

| Fact (player's words) | Source | Banner | Friend's notification | Invite prompt | In-game (section 4) | Store page | Posts |
|---|---|---|---|---|---|---|---|
| **10 friends** | C4 | ✓ | – | ✓ | ✓ | ✓ | ✓ |
| A friend must be **new to The Grind Line** | P1 | ✓ | – | ✓ | ✓ | ✓ | ✓ |
| They **join through your invite** (or your link) | P1 | ✓ | – | – | ✓ | – | ✓ |
| They **reach Level 4** | P1 | ✓ | – | ✓ | ✓ | ✓ | ✓ |
| **Each friend counts once** | P2 | – | – | – | ✓ | – | ✓ |
| **Up to 3 friends count each day** | P3 | ✓ | – | – | ✓ | – | ✓ |
| It counts **while you're offline** | P4 | – | – | – | ✓ | – | – |
| **Yours for good**, one per player | P6 | ✓ | – | – | ✓ | ✓ | ✓ |
| **It can't be bought** (never for cash or Robux) | C5 | ✓ | – | – | ✓ | ✓ | ✓ |
| Its name: **Electric Scooter** | P8 | ✓ | – | ✓ | ✓ | ✓ | ✓ |
| Ride it **from Level 1**, at **28 studs a second** | C2, C3 | – | – | – | Garage | – | ✓ |
| **4 colours**, changed any time in the Garage | P7 | – | – | – | Garage | – | ✓ |
| The friend gets **no gift** | P10 | Nothing promises one | ✓ | – | ✓ | – | ✓ |

**Never used anywhere near the scooter:**
- Buy, Price, Sale, Deal, $0, Free, Robux, the Robux icon;
- Get it now, Claim, Unlock now, Exclusive offer;
- Limited time, Hurry, Last chance, or any countdown.

**Always used:** earn, invite, referral reward, yours for good, not for sale.

No comparison with the Cruiser Bicycle appears anywhere (plan risk R3: the bike still sells for $300).

---

## 2. The reward banner (Creator Hub)

**Where:** Creator Hub → Creations → The Grind Line → Engagement → Referral Rewards → Add Reward
Details. Then Save, then Publish. Only one banner is shown at a time. It appears at the top of
Roblox's invite screen.

| Field (Roblox's) | Recommended | Alternative |
|---|---|---|
| **Icon** | The image in 2.1 | – |
| **Reward name** | **Electric Scooter** | Invite 10 friends: Electric Scooter |
| **Description** (optional; we use it) | **Invite friends who are new to The Grind Line. When 10 of them join through your invite and reach Level 4, the Electric Scooter is yours for good. Up to 3 friends count each day. It can't be bought.** | If the preview cuts it: **10 new friends who join through your invite and reach Level 4 earn you the Electric Scooter. Up to 3 count a day. Never for sale.** |
| **Start date** | The day after the game goes public (Roblox's one-day rule) | – |
| **End date** | The latest date Creator Hub allows, with a reminder to renew it a week before | – |
| **Reward limit** (optional, "rewards per inviter") | **1**. One scooter per player (P6), so no one expects a reward per friend | Left empty |

- **Character limits:** Roblox's page gives none for the name or the description. Julie checks the
  preview before publishing. If anything is cut, she uses the alternative.
- **P12's line** "Invite 10 friends, ride free: earn the Electric Scooter" is replaced by the
  name and description above. They say the same thing without "free", and they add the rules
  the friend must meet.

### 2.1 The banner image: brief

Roblox's only instruction is to replace the default icon "with an image that represents your game".
It gives no size or format.

- **Size:** a square PNG, **1024 × 1024**.
  - Keep the scooter inside the middle 80%, in case Roblox crops it to a circle or a rounded
    square.
  - It must still read as a scooter at 64 × 64.
- **Subject:** the **approved Electric Scooter**, exactly as it is in the game (Roblox's accuracy
  rule).
  - Its default colour, a three-quarter front view, lights on.
  - No rider.
  - On a Maplewood sidewalk at blue hour, the same mood as the phone's default wallpaper (Blue
    Hour). The background is softly blurred, so the scooter stands out.
- **How it's made:** a polished render of T&L's approved model, taken in Studio, in line with
  Julie's realistic-look standard.
  - A generated picture is used only if it matches the model exactly.
  - Julie picks the design from candidates A, B and C once the scooter's planning reopens (C10),
    and T&L builds it after that. The render is taken after Julie approves the built scooter.
  - Executive Development takes it in a Studio turn. Marketing checks it against this brief.
- **Never in it:**
  - text, numbers, prices, the Robux icon or the word "free";
  - real brands or logos, including any real scooter maker's shapes or marks (the same rule that
    held back two wallpapers);
  - real people, other games' characters or Roblox's logo.
- **The alternative, only if Julie wants it:** the game's own icon, with the scooter in front.

---

## 3. The invite: the friend's notification and the inviter's prompt

### 3.1 The friend's notification string

- **What it is:** the text the invited friend receives.
- **Where it's created:** Creator Hub → Creations → The Grind Line → Engagement → Notifications →
  Create a Notification String.
- **Its rules:** it must contain **{experienceName}**. It may contain **{displayName}**, the
  inviter's display name. These are the only two placeholders.
- **Its identifier** (only Julie sees it): **FriendInvite**.
- **How the phone uses it:** each string has an asset id. Department 12 passes that id to Roblox's
  invite prompt (`ExperienceInviteOptions.InviteMessageId`).

| | Text | Note |
|---|---|---|
| **N-A (recommended)** | **{displayName} wants you to start your grind in {experienceName}!** | P12's draft, unchanged. It's short, friendly and in the game's voice |
| N-B | {displayName} invited you to {experienceName}. Start with nothing and build your empire! | Uses the game's tagline. Longer |

**No scooter in the notification.** The friend gets nothing for joining (P10). If Julie adds a
welcome gift later, the notification can say so then.

**One string for each experience.** Roblox ties a notification string to one game, like a badge.
Grind Line Test and The Grind Line are separate experiences, so:
- Julie creates the same string in both;
- the phone picks the right id for the game it's running in (Department 12 and Gameplay agree
  where the two ids live);
- without the string, Roblox sends its default text (the inviter's names and the game's name), so
  nothing breaks.

### 3.2 The inviter's prompt message (optional)

The phone can add a line to the inviter's own invite screen (`PromptMessage`). Roblox hides the line
completely if it's too long for the screen, and gives no limit. So it's kept short. Department 12
checks it on a phone.

| From | Recommended | Shorter fallback |
|---|---|---|
| The Garage's and Shopping's scooter cards | **New friends who reach Level 4 count toward your Electric Scooter** | Invite friends to The Grind Line |
| People's "Invite friends to play" | The same line, until the scooter is earned; then none | – |

---

## 4. In-game wording for Department 12

Plan dependency 4 says Marketing's approved wording comes before Department 12's screens. The
layout and the in-game spelling stay Department 12's. Placeholders are in [brackets].

| Screen (plan P4, P9, P10) | Wording |
|---|---|
| **Garage, locked card** | **Electric Scooter** · Referral reward · not for sale. Progress: **Invite friends: [3] of 10**. Help line: **A friend counts when they're new to The Grind Line, join through your invite and reach Level 4. Up to 3 count each day.** Button: **Invite friends** |
| **Shopping, Vehicles tab** | Name: **Electric Scooter**. In the price's place: **Referral reward · not for sale**. Summary: **28 studs a second, from Level 1. Earned by inviting 10 new friends.** Button: **Invite friends**. Never Buy, Get, Free or $0 |
| **People, under "Invite friends to play"** | **Electric Scooter: [3] of 10 friends** (hidden once earned) |
| **A friend counts** (toast) | **[Display name] reached Level 4: [4] of 10 for your Electric Scooter** |
| **A friend reaches Level 4 with today's 3 already counted** (only if P3 holds them over to the next day; Gameplay to confirm) | **[Display name] reached Level 4. They'll count tomorrow: up to 3 friends count each day.** |
| **Back after being offline** (P4) | **While you were away, [2] friends reached Level 4: [6] of 10.** |
| **Scooter earned** (card) | **You earned the Electric Scooter!** 10 friends joined and reached Level 4. It's in your Garage, yours for good. Button: **Open Garage** |
| **Garage, owned** | **Electric Scooter** · Referral reward. Colours: the live 3D preview (C7), with the 4 colours from the vehicle library's paint list (C9) |
| **The friend's welcome card** (P10) | **Welcome to The Grind Line! You joined with [display name].** Nothing about a gift |

- **Names shown:** only Roblox display names, never usernames.
- **Where it's shown:** a friend's display name appears only on the inviter's own phone.

---

## 5. The store page line (the game's description on Roblox)

| | Line |
|---|---|
| **S-A (recommended)** | **Electric Scooter: a reward you can't buy. Invite friends who are new to The Grind Line, and when 10 of them reach Level 4, it's yours for good.** |
| S-B (shorter) | Earn the Electric Scooter by inviting 10 new friends who reach Level 4. It's never for sale. |

- **Where it goes:** the end of the description, under the game's own paragraph. The scooter is a
  feature of the game, not its headline.
- **When:** added on **banner day**, not launch day (section 9).
- **Where Julie edits it:** Creator Hub → Creations → The Grind Line → the description field.

---

## 6. Launch posts

**When:** on banner day, after Julie and a friend have seen the first real referral count (QA's
launch check in the plan). Not before, so no post promises something that isn't working yet. The
launch-day post for the game itself doesn't mention the scooter.

**Update announcement** (Roblox allows 60 characters at most, one every three days):
> New: earn the Electric Scooter by inviting friends

That's 50 characters.

**Short** (a group shout, if Julie has a group, or a social post):
> New: the Electric Scooter, a reward you can't buy. Invite friends who are new to The Grind Line.
> When 10 of them reach Level 4, it's yours for good. Open your phone's People app and tap Invite
> friends to play.

**Full** (an Experience Event's description, with the banner render as its own thumbnail; Roblox
event text, not the 60-character update):
> **The Electric Scooter is here**
>
> It's a vehicle you can't buy. You earn it by inviting friends.
>
> - Open your phone's People app and tap **Invite friends to play**.
> - A friend counts when they're new to The Grind Line, join through your invite and reach Level 4.
> - Each friend counts once, and up to 3 friends count each day.
> - Your Garage shows how far you've got: 3 of 10, 4 of 10…
> - At 10, the Electric Scooter is yours for good. Ride it from Level 1 at 28 studs a second, in
>   4 colours you can change any time in the Garage.
>
> It's never sold for cash or Robux.

- **Tone:** calm, as the Robux framework's rule 4 asks of all our selling: no countdown, no "last
  chance", no pressure on players to invite people they don't know.
- **Links:** none. The posts point to the phone, not to an outside site.
- **Social posts outside Roblox:** if Julie uses any, she uses the short text.

---

## 7. The buy-check: does anything suggest the scooter can be bought?

**Checked on 2026-12-19:**
- every `.md` in the repo;
- `src/`, read only;
- `tests/run.luau`;
- the three shared notes folders.

No banner, store text or post exists yet. Those get checked at the final pass below.

### 7.1 Findings today

| # | Where | What | Seen by players? | Action |
|---|---|---|---|---|
| B1 | Plan P12 | Banner draft: "ride free" | Not yet | Dropped from the banner (section 2). Julie confirms |
| B2 | `tests/run.luau:4657` | A test fixture: an item called "Scooter", **$900, Level 12, on sale** | No (test data only) | It contradicts C2 and C5, and could be copied into the real config. **Gameplay** renames it to a neutral test vehicle when the scooter work starts (asked 2026-12-19) |
| B3 | `Config/Vehicles.luau:9` | Comment: "later a scooter or a motorcycle" | No | None. It doesn't mention selling |
| B4 | Roadmap section 14, plan P9 | "never sold for cash or Robux", "Referral reward · not for sale", "Never a price" | Not yet | None. Consistent |

### 7.2 Traps in today's code, for the build (Gameplay and Department 12)

Nothing is wrong today, because the scooter isn't in the game.

**What's agreed (plan section 5, 2026-12-19):**
- Gameplay marks the scooter with a third `currency` value, **"Referral"**, beside "Cash" and
  "Robux", on the item `ElectricScooter`.
- `Items.priceText` shows "Referral reward · not for sale" for it.
- Department 12 only displays the result.

**The catch:** in each of the first four places below, the price-0 check comes first. A "Referral"
check added after it would never be reached. These are the places where the entry could still look
buyable, or be given to everyone:

| # | Where | What happens today with price 0 | What the build needs |
|---|---|---|---|
| B5 | `Items.isStandard` (`Config/Items.luau:526`) | Price 0 and no `grant` counts as a **free Standard item: every player owns it** | `isStandard` is false for a "Referral" item |
| B6 | `Items.priceText` (`Config/Items.luau:508`) | Price 0 shows **"Free"** before the currency is looked at | The "Referral" check comes **before** the price-0 check. Never "Free" or "$0" |
| B7 | `Items.shopList` (`Config/Items.luau:571`) | Standard items, and items with `grant`, are **left out of Shopping**. P9 wants a card there | Once B5 is right, the scooter is listed, with the Invite button and no Buy sheet |
| B8 | `Data/Inventory.luau:71–78, 147–151` | The server refuses `grant` items and Robux items. A price-0 item gets the reason "Owned" ("free items are already everyone's"), checked before the currency | "Referral" is refused as **NotForSale**, before the price check, in both the single purchase and the bundle purchase. A Lune test proves both |
| B9 | `Items.BUNDLES` | A bundle buys whichever of its items you don't own | The scooter is never in a bundle |
| B10 | Spoke & Pedal counter (`VehicleController.luau:283–291`) | Offers only vehicles of kind "Bicycle" | The scooter gets its own kind ("Scooter", T&L), so the counter never offers it with a Buy button |
| B11 | The Wallet app | Purchases show as lines such as "Vehicle Purchase" | The grant makes **no money line**, not even $0 |
| B12 | Analytics (`MetricsService`) | Shop purchases are logged as cash going out | The grant logs no economy event (section 8) |
| B13 | Level-up cards (`Util/Unlocks.luau:87`, `UnlockController.luau:143`) | Items priced 0 or less aren't listed. The card's price line knows only Robux and cash | Nothing needed while the scooter stays at price 0. If it's ever given a price, the card would show "$" |
| B14 | The `currency` field's types | `Config/Items` and `Config/Lifestyle` allow only "Cash" and "Robux". `Data/Inventory` and `Util/Unlocks` take any text, and treat anything that isn't "Robux" as cash | "Referral" is added to the two typed lists. Inventory and Unlocks check for it by name, so it never falls through to cash |

### 7.3 One recommendation for Julie (D2)

**No Robux product for the scooter at all, not even paid colours.** The Robux framework lists
vehicle skins as a possible product. A paid scooter skin would put the Robux icon next to a vehicle
that "can't be bought", and players would read it as a price. The four colours stay free, from the
vehicle library's paint list (C9).

### 7.4 The final pass (once the scooter is built and before its referral screens switch on, with QA, in Grind Line Test with the test switch)

**Every screen state, at 0, 3, 9 and 10 friends:**
- the Garage;
- Shopping (all tabs, and the search, if there is one);
- People;
- the cards and toasts;
- the Wallet;
- the Spoke & Pedal counter;
- the level-up cards at Levels 2–5.

Check that none of them shows **a price, "Free", Buy, Get or the Robux icon** next to the scooter.

**Then on banner day:**
- the banner's preview;
- the store page text;
- the game's icon and thumbnails;
- the posts.

I'll ask QA to add these lines to its test plan once the wording is approved.

---

## 8. The analytics funnel (P13)

**Status:**
- Julie approved referral analytics on 2026-12-19 (C12). Gameplay has half a day for the events in
  its seven.
- This design was sent to Gameplay on 2026-12-19. Gameplay confirms or changes it in its scooter
  spec, not before the scooter's planning reopens (C15, C16).
- Gameplay builds it, in the same style as its Levels funnel (`Util/Metrics`,
  `Server/MetricsService`).

**Four questions for that spec:**
1. Do the names fit?
2. Does Roblox's prompt-closed event report recipients?
3. Is there a limit on funnel steps?
4. Does a friend held over by the 3-a-day limit count later?

**Why two funnels:**
- A Roblox funnel follows one player.
- A referral involves two: the inviter, and the friend.

So each player gets their own funnel, and five events connect them.

**Roblox's limits:** 10 funnels and 100 custom event names. With the existing Levels funnel, this
uses 3 funnels and adds 5 events.

### 8.1 Funnels (one-time, each step counted once per player)

| Funnel | Who | Steps |
|---|---|---|
| **Scooter** | The inviter | 1 Invited · 2 1 friend · 3 3 friends · 4 5 friends · 5 8 friends · 6 Scooter earned |
| **Invited friend** | The friend: only a player new to the game whose join names an inviter (`GetJoinData().ReferredByPlayerId`) | 1 Joined from invite · 2 Finished first job · 3 Reached level 2 · 4 Reached level 3 · 5 Reached level 4 |

**Steps reached while the inviter was offline:** they're logged when the inviter next joins (P4),
the same way the Levels funnel fills in levels.

### 8.2 Custom events (value 1 unless stated)

| Event | Logged for | Field | Shows |
|---|---|---|---|
| **InviteOpened** | Inviter | The button's screen: People, Garage or Shopping | Invites sent. If Roblox says who an invite went to when the prompt closes, the value is the number of friends; Gameplay to check. Links copied and shared outside Roblox can't be counted |
| **ReferralJoin** | Friend | New or Returning | Friends who join, and how many invites reach people who already play |
| **ReferralCounted** | Friend, at the moment they count | The inviter's new count, as a band: 1–3, 4–6, 7–9, 10 | Friends who count |
| **ReferralHeld** | Friend | – | Reached Level 4 with the inviter's 3 a day already full. Kept only if a held friend counts later (P3; Gameplay to confirm) |
| **ScooterEarned** | Inviter | – | Scooters earned. The value is the days from the first counted friend to the 10th |

### 8.3 Rules

- **No user ids or names in any field.** This protects privacy and stays inside Roblox's limit of
  8,000 field combinations.
- **No economy event for the grant** (B12).
- **The test switch's fake joins stay out of the live numbers.** The switch exists only in Grind
  Line Test, which has its own analytics.

### 8.4 What Julie sees, and what "working" means

**Julie's four numbers** (from Creator Hub's analytics, in its funnels and custom events pages):

| Number | Comes from |
|---|---|
| Invites sent | InviteOpened |
| Friends who join | ReferralJoin, New |
| Friends who reach Level 4 | Invited friend, step 5 |
| Scooters earned | ScooterEarned (and Scooter, step 6) |

Roblox's docs name no built-in referral dashboard, so these events are our only measure.

**Proposed signs, reviewed 4 weeks after launch:**
- Invited friends reach Level 4 **at least as often as other new players** do (Levels funnel, step
  4). Much lower suggests fake accounts (plan risk R2).
- ScooterEarned values bunched at 4 days, the fastest possible, are flagged for Executive
  Development's review (P3).
- The Scooter funnel shows where inviters give up (most likely between 3 and 5 friends). That's
  evidence for Julie if she ever wants to change the 10. The 10 is her confirmed decision and stays
  unless she says otherwise.

---

## 9. Timing: the day-one gap (D1: decided, option A)

**Decided by Julie, 2026-12-19** (via Executive Development):
- The referral campaign stays inactive until Roblox's referral system is eligible and working.
- Before launch, the platform's actual requirements are confirmed. That's on the pre-launch
  checklist for Marketing and Executive Development.

What follows is the reasoning, kept for the record.

**The gap:**
- Roblox's referral system is open to a game "live for at least one day".
- Its docs don't say whether a join on that first day carries `ReferredByPlayerId`.
- If it doesn't, friends invited on launch day never count. Their inviters would see "0 of 10" after
  doing everything right.

**The options:**

| | What | Effect |
|---|---|---|
| **A (recommended)** | The scooter's referral screens switch on **with the banner**, the day after launch: the Garage card's progress, Shopping's Invite button, People's progress line. The scooter's Garage card can show "Coming soon" on day one | No invite is wasted. The store line and posts go out the same day |
| B | Everything switches on at launch, as the plan says now | Simpler, but day-one invites may not count, and the first complaints come on launch day |

**A is decided.** Gameplay's scooter spec builds the switch-on.

**What gets confirmed before launch** (Marketing and Executive Development, written before launch,
checked again on launch day):
- the game is public and has been live at least a day;
- it meets the Community Standards;
- the banner's fields;
- a notification string for each experience;
- `ReferredByPlayerId` arriving on a real referred join.

**Who can see the game also matters here.** A game published without the full content-rating
questionnaire reaches only age-checked players aged 16 and over (`STORE_PAGE_AND_LAUNCH_MARKETING.md`,
7.1), so most invited friends couldn't even join.

---

## 10. Julie's decisions, in the order they're needed

| # | Decision | Recommended | Needed before |
|---|---|---|---|
| D1 | When the scooter's referral screens switch on (section 9) | **Decided 2026-12-19: A**, inactive until Roblox's referral system is eligible and working | Done |
| D2 | No Robux product for the scooter, not even colours (7.3) | Yes | **Gameplay's scooter spec**, when the scooter's planning reopens |
| D3 | P12: drop "ride free"; no scooter in the friend's notification | Yes | **Gameplay's scooter spec** (with P12) |
| D4 | The friend's notification string and the inviter's prompt line (section 3) | N-A, and the prompt line in 3.2 | **Department 12 builds the invite** |
| D5 | The in-game wording (section 4) | As written | **Department 12 builds the screens** |
| D6 | The banner: name, description, reward limit, dates (section 2) | "Electric Scooter", the long description, limit 1 | **Banner day** (the day after launch at the earliest) |
| D7 | The store page line and the posts (sections 5, 6), and posting on banner day | S-A, both posts | **Banner day** |
| D8 | The banner image (2.1) | A render of the approved scooter | **Banner day**; it comes with the built scooter's look approval |

**If Julie changes P1–P10 after D4 and D5 are approved,** sections 1–6 are reworded the same day.

---

## 11. Julie's Creator Hub time (about 40 minutes)

| When | What | Time |
|---|---|---|
| **Once D4 is approved** | Create the notification string **FriendInvite** in **both** The Grind Line and Grind Line Test (Engagement → Notifications → Create a Notification String). Copy each one's asset id (⋯ → Copy Asset ID) and send both to Executive Development. If Creator Hub won't take it before the game is public, the phone uses Roblox's default text until launch | 10 min |
| **Banner day** (the day after the game goes public) | Engagement → Referral Rewards → Add Reward Details: the icon, name, dates, description and limit from section 2. Check the preview. Save, then Publish. Executive Development checks it against section 1 first | 15 min |
| **Banner day**, after the first real referral counts | Add the store line to the game's description. Post the update | 15 min |

The friend who helps QA's first real referral check plays about 15–20 minutes. That isn't Creator
Hub time.

**This is more than the plan's "about 30 minutes".** The extra 10 is the second notification string,
for Grind Line Test.

**Not counted here:** the data-deletion registration (C13, `User_{UserId}` and `Player_{UserId}`).
It's Julie's own Creator Hub step, already on the roadmap's mandatory pre-launch checklist (section
12). **Suggested for that checklist** (Executive Development's call):
- the notification string, in both experiences;
- the banner;
- the store line on banner day.

---

## 12. Estimate and schedule

**2 working days** in all, as the plan says. About **½ day is done** on disk today (these drafts,
the buy-check and the funnel proposal). **1½ days remain**, all once the scooter's planning
reopens:

| When | Work | Days |
|---|---|---|
| 2026-12-19 | Drafts, buy-check, funnel proposal (this document) | ½ (done) |
| **When the scooter's planning reopens** (C16) | Final wording once P1–P10 are decided; the funnel fixed with Gameplay; the buy-check lines handed to QA's test plan | ½ |
| **Once Department 12's screens and the built scooter exist** | Check the screens against section 4; the banner image against 2.1; the final buy-check pass with QA (7.4) | ½ |
| **Public launch, then banner day** | Banner check with Executive Development before Julie publishes; store line and posts | ½ |

Nothing here needs Studio, and nothing holds up the launch or the milestone before it.

---

## 13. Risks (Marketing's part)

| # | Risk | What reduces it |
|---|---|---|
| M1 | **The banner or any text stops matching the rules** (plan R6), for example if P3 changes after the wording is approved | One fact table (section 1). Executive Development checks the banner before Julie publishes it |
| M2 | **Day-one invites don't count** (section 9) | D1, option A |
| M3 | **The notification string belongs to the wrong experience**, so invites go out with Roblox's default text | Create it in both experiences. QA checks the first real invite's text on banner day |
| M4 | **Unknown text limits:** banner name and description, and the prompt line that Roblox hides when it's too long | Short alternatives are ready. Julie checks the banner preview. Department 12 checks the prompt on phones |
| M5 | **A plain config entry makes the scooter look buyable, or gives it to everyone** (B5–B11) | The build rules in 7.2. Gameplay's Lune tests. The final pass in 7.4 |
| M6 | **Players feel pushed to invite strangers** | Calm wording with no countdowns. Roblox's own invite screen, which lists the player's friends first |
