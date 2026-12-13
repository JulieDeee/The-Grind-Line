# Milestone 8: social and community

Written 2026-12-13, after Milestone 7B was approved as development complete. The baseline is
commits 1e45103, b5466eb and 6a081a2, place version 440 and 236 passing tests.

**Scope change (2026-12-13, your decision):** home invitations and visits are **deferred until
players can buy private residential property** in later levels.
- Maplewood's starter apartment stays a personal space for furniture and decoration only.
- There is no apartment instancing, guest furniture drawing or visitor isolation.
- Inviting people home becomes a benefit of owning property, one more reason to upgrade.
- The general invitation system is kept, for community activities now and property invitations
  later.

The visit design is recorded in [FUTURE_PROPERTY_BACKLOG.md](../world/FUTURE_PROPERTY_BACKLOG.md).

**Second scope change (2026-12-13, your decision):** the **Park Clean-up is removed**, because
Grounds Clean-up already exists as a paid assignment, and so are its achievements. Nothing replaces
it. Maplewood keeps two scheduled community activities: the **Running Club** and the **Evening
Social**. A **Bicycle Club** goes on the Westbridge development backlog, because Maplewood is too
small for a meaningful cycling route.

**Decisions (2026-12-13):**
1. Who can invite: **Everyone in this server** by default.
2. Evening Social: **build it**, achievement only.
3. Leaderboard: **Professional XP**; the weekly board shows **jobs finished this week**.
4. Profile earnings: **hidden unless the player opts in**.

**Progress**

| Phase | Status |
|---|---|
| 8.1 Social foundation | **Built and checked in Studio (2026-12-13), place version 443, 239 tests pass.** The two-player checks (inviting a real second player, blocking, Friends only) wait for Phase 8.4. |
| 8.2 Community activities | **Built and checked in Studio (2026-12-13), place version 446, 241 tests pass.** Running with another player (the runners list, "Finished with", Running Mates) waits for the Phase 8.4 two-player test. |
| 8.3 Leaderboards | **Built and checked in Studio (2026-12-13), place version 449, 246 tests pass.** The experience-wide board, Friends and Global tabs need the published game and your Creator Hub steps (below); Studio shows a preview of this server only. |
| 8.4 Testing and closeout | **In progress.** Single-player checks done (the Social finish card seen on screen). The checklist is Part L of [MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md) and guide session 5. Waiting for your two-player Studio test (L-B); then the closeout report. |

**What Phase 8.1 added**
- **Contacts has two tabs:** Customers (as before) and People (the other players in this server,
  friends first, leaving out anyone either side has blocked).
- **A profile page** for each player: picture, names, level, title, stars; career (jobs, perfect
  jobs, Professional XP, packages, top three skills, working since); community (Fitness level,
  runs, achievements); lifestyle (home address, furniture count, vehicle). Career earnings only
  with the player's own switch. Buttons: **Invite to the Running Club** while it's gathering (or
  within its 5-minute reminder), and **Block** (Roblox's own block prompt).
- **Under the People list:** Invite friends to play (Roblox's game invite), See my profile, Who can
  invite me (Everyone in this server, Friends only, No one), Show career earnings.
- **The invitation card** at the top of the screen: who, which event, where, a countdown, Not now
  and On my way (directions to the meeting point). It steps aside while a call rings and comes
  back afterwards. The sender hears "Not this time" for a decline or an expiry, never which.
- **Deviations from the plan (small):** the People tab lives in its own module, `PeopleApp`
  (as CommunityApp does), so PhoneController stays the same size; the remotes are `GetPeople`
  (added, for the list), `GetProfile`, `SendInvite` (named for what it does), `InviteAnswer`,
  `SocialUpdate` and `BlockList`. Invitations open from the event's reminder time (5 minutes before)
  until its gathering ends, and last at most 5 minutes.

**Phase 8.1 checks**
- Lune: the invitation rules (settings, blocks both ways, busy, one per pair, cooldown after a
  decline or expiry, three declines, three a minute, closing, leaving) and the public profile (a
  full save in; every key out is on an allowed list; no cash, Bank, earnings unless opted in).
- Studio (one player): the People tab and settings (Friends only saved to the attribute), my
  profile (only allowed fields; Maplewood Professional title), self-invitation refused, the
  invitation card, the card hiding during a ringing call and returning, Not now, directions on
  On my way. No errors in the output.

**What Phase 8.2 added**
- **The Evening Social:** every hour at :45 at the park gazebo (reminder at :40, 1 minute to
  gather, 3 minutes long). Stay in the circle to the end (all but 15 seconds) and it counts.
  Three residents walk over from the pedestrians in their own clothes and go home afterwards.
  No XP or money. Its own wording throughout ("It starts in", "Thanks for coming!", "See you!").
- **Running Club together:** the banner and the Community card list who else is there ("with
  Alex, Sam and 2 more"; "4 runners: …"); the finish card says who finished before you; a run
  that two or more players finish counts once as a run together.
- **Invite players here** on each event card, from its reminder time until its gathering ends;
  it opens Contacts on the People tab.
- **Three Community achievements** (recognition only): Running Mates (a run together, Bronze),
  Community Regular (a run and a Social, Bronze), Good Neighbor (5 Socials, Silver). No Clean-up
  achievement (a test checks).
- **Deviation (small):** the counts are kept with each event's own record rather than new `Stats`
  fields: `Events.RunningClub.Together` and `Events.EveningSocial.Completed` (the way runs are
  already counted). No change to the Running Club's rewards.

**Phase 8.2 checks**
- Lune: the Social's schedule and settings; it never overlaps the Running Club, reminders
  included; its guests stand inside the circle; the three statistics and achievements (running
  alone earns none; a Social and a run earn Community Regular); the count of 11 achievements.
- Studio (one player): a full Social from the gathering to the end (banner, circle, progress bar,
  three residents arriving, the finish card, the count saved as 1, the residents released), the
  Community card's wording and Invite players here opening People. No errors. After that test the
  finish card's achievement line was shortened and its button relabelled "See you!"; that small
  wording change is synced and saved but not yet seen on screen.

**What Phase 8.3 added**
- **Level in Roblox's player list** (`leaderstats`). The player list stays this server only.
- **Professional XP for Roblox's Friends and Global tabs**: lifetime, never resets. One
  OrderedDataStore, `ProfessionalXP`, key `User_<UserId>`, written for every player on joining and
  after each finished job.
- **The weekly Community Board**: on the Community Center lobby's south wall, between the doorway
  to the Certification Office and the back wall, opposite the job board. Forest green frame, a thin
  muted gold line, cream face, a brass plaque. It shows the **experience-wide** top 10 for jobs
  finished this week, the same in every server (refreshed every 5 minutes), offline players
  included, and "Last week's neighbors of the week" (the top 3) at the foot. Resets Monday 00:00
  UTC.
- **My place in the Community app**: Events tab, "Community Board · this week": your rank (also
  when you're outside the top 10), your jobs this week, the top 10 with you highlighted, and when it
  resets. Further down than 100th it says "Outside the top 100" with your own count.
- **What counts**: only a job JobService confirms as finished, once per job (a delivery route is
  one, however many packages). Abandoned jobs, partly delivered routes, cancelled jobs and community
  activities never count. The count is kept in the save (`Weekly = { Week, Jobs }`) so it follows
  the player between servers; lifetime statistics are untouched.
- **Recognition only**: no cash, XP or anything else for a place. No money is ever shown.

**How it scales** (hundreds of thousands to millions of players)
- **One fixed weekly store**, `WeeklyJobs`, key `User_<UserId>`. The value carries the week as well
  as the count (week number x 1,000,000 + jobs; week 1 is the week of 7 December 2026), so each
  server reads only this week's entries with a value range, and last week's entries simply fall
  below it. Nothing has to be deleted at the reset, old weeks never pile up, and one RTBF template
  covers it. The numbers stay under 2^31 for 40 years.
- **Writes**: each player at most once a minute and only when a score changed, plus on leaving
  and when a server closes. In practice that's two small writes per finished job. Roblox allows 20
  per player per minute across the experience.
- **Reads**: one read of this week's top 100 per server every 5 minutes, plus one in the week's
  last minute. Roblox allows 2 per player per minute, so this is far inside the limit at any size.
  No per-player rank queries: ranks come from that page, with this server's players' counts put in
  fresh from their saves (so your own count is never behind).
- **Last week's top 3**: taken from a server's final read of the week and kept in one small
  DataStore entry (`CommunityBoard` / `LastWeek`: three user ids and counts, overwritten each week)
  so later servers show the same names. If nobody was playing at the reset, it falls back to what
  is left of last week in the store.
- **Every DataStore call is in pcall**; a failed read keeps the last board.
- **Limitation**: an exact rank beyond the top 100 would need reading the whole list, which doesn't
  scale, so the app says "Outside the top 100".

**Phase 8.3 checks**
- Lune: week start and ISO week names (Sunday 13 December is week 50, Monday 14 December week 51,
  1 January 2027 is in week 53 of 2026); the reset; the count restarting each week while lifetime
  statistics stay; the weekly value's encoding and range; ranks with ties; only finished jobs
  counted and no rewards (a source check).
- Studio (one player, no API access, so the board shows "Studio preview (this server)"): Level in
  the player list; a real finished job added 1, a quit job added nothing; the board drawn with the
  name and count; the Community app's card showing "You: #1", the count, the top row highlighted
  and the reset time. No new errors (Roblox's own "Studio access to APIs" notices are expected).
- Not checkable in Studio: the experience-wide board across servers, the Friends and Global tabs,
  and last week's top 3. They need the published game (Phase 8.4 and your checks below).

**Your Creator Hub steps (Phase 8.3)**
1. **Publish** the place (Studio: File > Publish to Roblox), so live servers run the new scripts.
2. **Play once in the live game** and finish one job. That writes your first scores, so the
   stores exist before you register them.
3. **Register the Friends and Global leaderboard.** In Creator Hub
   (create.roblox.com/dashboard/creations), open The Grind Line and go to its **Leaderboard** page
   (Roblox's docs call it that; it may sit under a menu group). Click **Create**, choose the
   ordered data store **`ProfessionalXP`** (scope **global**, keys `User_<UserId>`), give it the
   name **Professional XP**, save, then make sure it shows as **Active**. Only one can be active.
4. **Don't register `WeeklyJobs`** as a Roblox leaderboard: its values carry the week number, so
   Roblox would show numbers like 2000008. The Community Board reads it itself.
5. **Check it**: join the live game, open the player list (Tab), look at the Friends and Global
   tabs for Professional XP, and look at the Community Board in the Community Center lobby.
6. **Optional, data deletion (RTBF, a Roblox beta):** Creator Hub > The Grind Line > **Data Stores
   Manager** > **RTBF Deletion** > **Create Template**. Make two: Type **Ordered Key**, Data Store
   `ProfessionalXP`, Key Pattern `User_{UserId}`, Scope `global`; and the same with Data Store
   `WeeklyJobs`. (`{UserId}` is case-sensitive.)
7. **Not needed:** Studio access to API services. Turning it on would make Studio playtests write
   to the live saves and boards.

**The aim:** meaningful time with other players, mostly by reusing what Maplewood already has. A
small, careful milestone, so that finishing Maplewood and starting Westbridge (the Level 30 launch
path) isn't delayed.

## 1. Summary

| # | Feature | Scope |
|---|---|---|
| 1 | ~~Home visits~~ | **Deferred** to private property ([backlog](../world/FUTURE_PROPERTY_BACKLOG.md)). |
| 2 | **Player profiles** | A profile card for anyone in the server: level and title, stars, career, skills, fitness, achievements and home. Cash and money stay private. |
| 3 | **Community activities** | The Running Club becomes a group activity (who's running, finishing together, inviting other players). ~~Park Clean-up~~ removed (Grounds Clean-up is already a paid job). |
| 4 | **Leaderboards and recognition** | Level in Roblox's player list. A **weekly Community Board** in the Community Center. Roblox's built-in Friends and Global leaderboard tabs. Community achievements. |
| 5 | **Gatherings** | A small **Evening Social** at the park gazebo, run as a Community event, with neighbors (NPCs) joining. Approved, achievement only. |
| — | **Invitations** | One invitation system with safety controls, used now to invite players to community events. Built so that property, parties and business invitations can plug in later. |

There is **no free text anywhere**: every invitation, card and notice is the game's own wording,
and conversation stays in Roblox's chat. That removes the biggest safety and moderation cost.

## 2. Existing systems we reuse

| System | What it gives Milestone 8 |
|---|---|
| **PlayerDataService** | Everything a profile shows is already saved: level, stars, Stats (jobs, perfect jobs, packages), SkillXP, Fitness XP, Achievements, Homes, Wardrobe, FirstJoinTime. Settings and attributes already flow back to the client (the 7B settings did). |
| **EventService** (5A) | Real-world schedule, gathering, sign-in, plug-in activities by `kind`, pausing calls, rewards once per run, NPC pacers borrowed from PedestrianService. The Evening Social is one new plug-in on the same rails. |
| **AchievementService and Config/Achievements** | A "Community" category already exists, rewards are recognition only, and the medal notice and the Community app's Achievements tab already exist. |
| **Contacts (phone)** | Customer rows, portraits and actions. A new **People** tab lists the players in this server, and opening one shows their profile. |
| **Phone notices** (calls, toasts, held notices from 7B) | An invitation arrives as a small card that never covers a ringing call. |
| **NavigationController** | The arrow to an event's meeting point. |
| **CallService.setPaused and isBusy** | Calls pause during events (as today); invitations never reach a player on a call or a job. |
| **RateLimiter** | Invitation cooldowns and spam limits. |
| **The Community Center, park, fountain and gazebo; the residents and pedestrians** | Every location in this plan is an existing one. There are no new buildings. |

## 3. Invitations

One server-side system, **InviteService**, handles every kind of invitation. Milestone 8 uses one
kind, **Event**:
- "Sam invited you to the Running Club at the fountain, starting in 3 minutes."
- **Go** (shows the arrow) or **No thanks**.
- It can be sent from a profile, or from the event's gathering card ("Invite players here"), during
  an event's reminder or gathering window. It expires when the gathering closes.

**Built to extend:** each kind has a policy (who may send, who may receive, expiry, cooldown, what
accepting does). Later kinds plug in without changing the core:

| Kind (later) | Comes with |
|---|---|
| `Visit` | Private residential property ([backlog](../world/FUTURE_PROPERTY_BACKLOG.md)) |
| `Party` | Private parties, catered events, weddings, corporate gatherings |
| `Partnership`, `Subcontract` | Player-owned businesses, partnerships, contract bidding and subcontracting |
| `JobOffer` | Employees and management |

## 4. Player profiles

**Where:**
- the phone's Contacts app, new **People** tab: the players in this server, friends first;
- a profile button on an invitation card.

**What a profile shows**, built on the server by a pure `PublicProfile` builder, so a test can
prove what never leaves:

| Section | Shown | Never shown |
|---|---|---|
| Header | Roblox display name and @username, avatar headshot, level and title ("Maplewood Professional"), ★ stars, "Playing since December 2026" | Cash, Bank, transactions |
| Career | Jobs finished, perfect jobs, Professional XP, top 3 skills, packages delivered, largest route | Earnings, unless the player turns on "Show career earnings" (off by default) |
| Fitness | Fitness level, Running Club runs | — |
| Achievements | Medals earned (icons), count of earned / total | Progress toward unearned ones |
| Lifestyle | Home name, number of furniture pieces, the vehicle they ride | Inventory list, prices, the home's layout |

**Actions on a profile:**
- **Invite to the Running Club** (or the next event), during its reminder or gathering window;
- **Block** (Roblox's own prompt, `StarterGui:SetCore("PromptBlockPlayer")`).

Profiles are only for players **in this server** in Milestone 8. Looking up a player in another
server is deferred.

## 5. Community activities

All are optional, never cost anything, and use the EventService rules already approved for the
Running Club: rewards once per run, only for a completion the server confirmed, and calls paused
while taking part.

**A. Running Club, together** (no new location)
- The gathering card lists who's running ("4 runners: Alex, Sam and 2 more").
- The finish card shows everyone who finished this run.
- **Invite players here** on the gathering card.
- A Community achievement for running with others.
- **No change to its rewards** (100 Fitness XP, 25 XP).

~~**B. Park Clean-up**~~: removed 2026-12-13 (Grounds Clean-up is already a paid assignment).
Nothing replaces it.

**C. Evening Social** (approved; existing gazebo)
- Every hour at :45, for 3 minutes at the park gazebo.
- Two or three residents are borrowed from the pedestrians, the way the pacers are.
- Players gather, chat (Roblox chat) and use Roblox's emotes.
- Attending to the end counts toward a Community achievement. Recommended reward: **none**
  (achievement only).

**The schedule:** Running Club at :00 and Evening Social at :45, Maplewood's two scheduled
community activities. They never overlap.

**Later:** a **Bicycle Club** is on the Westbridge development backlog
([MASTER_DEVELOPMENT_ROADMAP.md](../world/MASTER_DEVELOPMENT_ROADMAP.md), section 6), for when
districts connect and a ride is worth taking.

## 6. Leaderboards and recognition

| Piece | How | Notes |
|---|---|---|
| **Here tab** (Roblox player list) | `leaderstats` with **Level** | Today the game has none. |
| **Friends and Global tabs** | Roblox's built-in leaderboard. The server writes one integer per player to one OrderedDataStore, key `User_<UserId>`. | **Professional XP** (grows with every job and never resets). You register the store in Creator Hub and turn on the active leaderboard; this needs the published game. |
| **Weekly Community Board** | A sign inside the Community Center (SurfaceGui on the lobby's south wall): this week's experience-wide top 10 for **jobs finished**. (Built 8.3: the Running Club and Evening Social regulars were left off to keep it to your spec.) | (Built 8.3) One OrderedDataStore, `WeeklyJobs`, key `User_<UserId>`, the value carrying the week (see "How it scales" above), written at most once a minute per player. Read every 5 min and cached. Names are Roblox display names (no filtering needed). |
| **Recognition** | Community achievements (below). Last week's top 3 shown on the board as "Neighbors of the week". | Recognition only; no rewards, like every achievement today. |

**New achievements** (Community category, Bronze to Silver; the home-visit achievements moved to
the property backlog; the Clean-up one removed):
- Running Mates: finished a run with others.
- Good Neighbor: 5 Evening Socials.
- Community Regular: finished at least one Running Club run **and** one Evening Social.

## 7. Social safety

| Safeguard | How |
|---|---|
| **No player-written text** | Every card is fixed wording with display names, and chat stays in TextChatService. Nothing needs TextService filtering. |
| **Who can invite me** | A setting in the phone: **Everyone in this server**, **Friends only** or **No one**. The default needs your decision (section 10); I recommend **Everyone in this server**. |
| **Blocking** | The client reads Roblox's block list (`StarterGui:GetCore("GetBlockedUserIds")` and the blocked/unblocked events) and tells the server for this session. Blocked players can't invite you and don't see you in People. A client can only ever block for itself. |
| **Declining** | "No thanks" on every card. Declines are silent to the inviter: they see only "Not this time". |
| **Cooldowns** | One open invitation per pair. After a decline or an expiry, no new invitation to that player for 5 minutes. After 3 declines from the same player in one session, invitations from them are declined automatically for that session. At most 3 invitations sent per minute. All checked on the server (RateLimiter). |
| **Never during work** | No invitations reach a player on a job or a call. A ringing call is never covered (7B). |
| **Nothing to trade** | No gifting, lending or money between players (deferred: exploit and scam risk). |

## 8. Scripts and data

**New**

| Script | Purpose |
|---|---|
| `Server/Services/InviteService` | One invitation system for every kind (`Event` now). It holds pending invitations, expiry, policy per kind, cooldowns, the block list and "who can invite me". |
| `Server/Services/PlayerCardService` | Builds and sends public profiles on request (rate-limited). Not named ProfileService, so it can't be confused with the save library. |
| `Server/Services/LeaderboardService` | leaderstats; OrderedDataStore writes (batched, pcall); the weekly board read and cache; (8.3) the board's SurfaceGui and the Community app's view. |
| `Shared/Util/Leaderboards` | (8.3) Pure rules: the Monday 00:00 UTC week, ISO week names, the weekly count, the weekly value's encoding and range, ranks. |
| `Shared/Util/Invites` | Pure invitation rules (cooldowns, policies per kind, the block list, the three settings), for Lune tests. |
| `Shared/Util/PublicProfile` | Pure profile builder: the save in, the public card out. Tests prove that cash, the Bank and earnings stay private. |
| `Client/Controllers/SocialController` | Invitation cards, the block list hand-off, the arrow. |
| `Client/Controllers/PeopleApp` | (8.1) The Contacts app's tabs, the People list, profile pages and the two settings. |
| Event plug-in `Gathering` (Evening Social) | Inside EventService, the way `Route` is. |

**Changed**

| Script | Change |
|---|---|
| PhoneController (Contacts) | People tab, profile page, invitation card slot, the "Who can invite me" and "Show career earnings" settings. |
| CommunityApp | Runners list, the new events, the new achievements. (8.2: plus Invite players here. 8.3: the "Community Board · this week" card.) |
| EventController | (8.2) The Social's banner and finish card; "with …" on the banner. |
| PedestrianService | (8.2) `borrowGuests`, and a walking pace for guests. |
| EventService and Config/Events | The Evening Social and its plug-in; runners list; invitations to events. |
| Config/Achievements and AchievementLogic | The new achievements and their statistics. |
| PlayerDataService and Template | The settings below; new statistics. |
| Net | Remotes: `GetPeople`, `GetProfile`, `SendInvite`, `InviteAnswer`, `SocialUpdate`, `BlockList`; (8.3) `LeaderboardUpdate`. |
| A Community Center wall (Studio) | (8.3) `kit/CommunityCenter`: the CommunityBoard model (`buildCommunityBoard()` adds it to the built place); LeaderboardService draws on its Face. |
| DevService | (8.3) Studio only: `BoardJobs` (adds to the weekly count only, nothing paid) and `BoardRefresh`. |

**Not changed:** HomeService, HomeController, HomeApp and the apartment.

**Save data** (added through Reconcile, so old saves get defaults):
- `Settings.InviteFrom = "Everyone"`
- `Settings.ShowEarnings = false`
- `Stats.RunsTogether = 0`, `Stats.Socials = 0` (built as `Events.RunningClub.Together` and
  `Events.EveningSocial.Completed`)
- (8.3) `Weekly = { Week = "", Jobs = 0 }`: this week's finished jobs

Invitations and the block list are session-only and never saved.

## 9. Multiplayer and persistence architecture

- **Server-authoritative throughout.** The client sends only intents: invite this user id, answer
  this invitation id. The server checks everything: both players are in the server, the setting,
  the block list, cooldowns, the event window, the invitee not working.
- **One server, one community.** Invitations and profiles work inside one server in Milestone 8.
  For friends elsewhere, **Invite friends to play** uses Roblox's own invite prompt
  (`SocialService:CanSendGameInviteAsync`, `PromptGameInvite`), and players in a Roblox Party
  arrive together (`Player.PartyId`). Cross-server invitations (MessagingService) are deferred.
- **Leaving cleans up.** PlayerRemoving clears that player's invitations, sent and received.
- **DataStore budget.**
  - Leaderboard writes are batched, at most one per player every 60 s, on leave, and on shutdown
    (BindToClose).
  - Board reads happen every 5 minutes per server.
  - All are wrapped in pcall; on failure the board keeps its last copy and says "Updating…".
  - This is well within Roblox's limits.
- **RTBF:** leaderboard keys use the `User_<UserId>` pattern Roblox's automated
  right-to-be-forgotten needs. You'd register the template in Creator Hub.
- **Performance:** the board is one SurfaceGui; the Social borrows existing pedestrians.

## 10. Phases and effort

| Phase | Content | Effort |
|---|---|---|
| **8.1 Social foundation** | InviteService and Util/Invites; the settings; the block list; People tab; profiles and PublicProfile; Roblox's game invite; Lune tests | About 2 sessions |
| **8.2 Community activities** | Running Club together and invitations; Evening Social (`Gathering`); achievements | About 1.5 sessions |
| **8.3 Leaderboards and recognition** | leaderstats; Friends and Global OrderedDataStore; weekly board in the Community Center; Neighbors of the week | About 1 session, plus your Creator Hub steps |
| **8.4 Testing and closeout** | Multi-player Studio tests, phone layouts (7B), docs, the checklist's new Part L, the guide's session for two players | About 1 session |

**Total:** about 5.5 sessions, down from 8 (home visits deferred, Park Clean-up removed). All
decisions are made (see the top).

## 11. Testing

| Kind | What |
|---|---|
| **Lune** | Invitation rules (setting, block, cooldowns, expiry, 3 declines, per-minute cap, event window, busy invitee); PublicProfile (cash, the Bank, earnings, inventory and home layout never present); weekly key from a date; Social attendance; new achievements |
| **Studio, one player** | Phone UI in all three 7B layouts; People and profile; the board; the events with NPCs |
| **Studio, Server & Clients (2–3 players)** | Invite, accept, decline, expire, cooldown, block. Runners list and finish card. Two players at the Social. Profiles of each other. You press Start (Test tab, 2–3 players) and I do the rest, as in Part B. |
| **Party Simulator** | Players in a party arrive and are listed together |
| **Published game (you)** | OrderedDataStore leaderboard tabs after registering in Creator Hub; settings and new statistics persist after a rejoin; Roblox's game invite |
| **Real phones (you)** | Invitation cards and People in portrait and landscape; tapping Go and No thanks; the board readable |

## 12. Risks and limitations

- **Small servers.** Social features need people. Roblox's invite prompt, parties, and the
  schedule (something every 30 minutes) help. Your server size setting is still to be confirmed
  (Milestone 6 note).
- **Block list on the client.** Roblox exposes the block list to the player's own client only. A
  modified client could hide its own blocks but can't affect anyone else, so the risk is nil.
- **Leaderboards need the published game** and a Creator Hub step. Studio can't show the Friends
  and Global tabs.
- **DataStore outages:** the board shows its last copy; gameplay never waits on it.
- **Studio can't test more than one player with my tools alone**, so multi-player tests need you to
  press Start.

## 13. Deferred

- **Park Clean-up:** removed, not deferred (Grounds Clean-up is a paid job).
- **Bicycle Club:** Westbridge development backlog.
- **Home invitations and visits:** until private residential property
  ([FUTURE_PROPERTY_BACKLOG.md](../world/FUTURE_PROPERTY_BACKLOG.md)).
- Cross-server invitations and profiles (MessagingService).
- Co-op jobs (two players on one job): it changes pay and the job system. Better with businesses
  and subcontracting in Westbridge.
- Gifting, trading and lending money or items.
- Custom text: signs, party invitations with messages.
- Private parties, catering, weddings and corporate events: reserved servers, venues and payments.
  Built on InviteService (kind `Party`).
- Business partnerships, contract bidding, subcontracting, employees and management: InviteService
  kinds `Partnership`, `Subcontract` and `JobOffer`, and the profile's career section. They belong
  with business ownership.
- Weekly rewards for leaderboard places, crews and guilds, a photo mode, and custom emotes.
