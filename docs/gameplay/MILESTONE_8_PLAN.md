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
Everything else below stands as planned.

**The aim:** meaningful time with other players, mostly by reusing what Maplewood already has. A
small, careful milestone, so that finishing Maplewood and starting Westbridge (the Level 30 launch
path) isn't delayed.

## 1. Summary

| # | Feature | Scope |
|---|---|---|
| 1 | ~~Home visits~~ | **Deferred** to private property ([backlog](../world/FUTURE_PROPERTY_BACKLOG.md)). |
| 2 | **Player profiles** | A profile card for anyone in the server: level and title, stars, career, skills, fitness, achievements and home. Cash and money stay private. |
| 3 | **Community activities** | The Running Club becomes a group activity (who's running, finishing together, inviting other players). One new event, a **Park Clean-up**, reuses the litter pickup and the park. |
| 4 | **Leaderboards and recognition** | Level in Roblox's player list. A **weekly Community Board** in the Community Center. Roblox's built-in Friends and Global leaderboard tabs. Community achievements. |
| 5 | **Gatherings** | A small **Evening Social** at the park gazebo, run as a Community event, with neighbors (NPCs) joining. Optional: see the decisions in section 10. |
| — | **Invitations** | One invitation system with safety controls, used now to invite players to community events. Built so that property, parties and business invitations can plug in later. |

There is **no free text anywhere**: every invitation, card and notice is the game's own wording,
and conversation stays in Roblox's chat. That removes the biggest safety and moderation cost.

## 2. Existing systems we reuse

| System | What it gives Milestone 8 |
|---|---|
| **PlayerDataService** | Everything a profile shows is already saved: level, stars, Stats (jobs, perfect jobs, packages), SkillXP, Fitness XP, Achievements, Homes, Wardrobe, FirstJoinTime. Settings and attributes already flow back to the client (the 7B settings did). |
| **EventService** (5A) | Real-world schedule, gathering, sign-in, plug-in activities by `kind`, pausing calls, rewards once per run, NPC pacers borrowed from PedestrianService. A Park Clean-up and an Evening Social are two new plug-ins on the same rails. |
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

**B. Park Clean-up** (new event; existing park and litter mechanics)
- Every hour at :30.
- The server scatters 20–30 litter pieces round Maplewood Park, using the same pieces and pick-up
  as the Grounds Cleanup jobs.
- Everyone who's signed in picks up from the **shared** pile. It ends when the park is clean or
  after 4 minutes.
- Completion means picking up at least 3 pieces.
- Rewards: **needs your approval**. Recommendation: 30 XP, and a Community achievement for clean-ups
  joined. No pay, no skill XP, no reputation.

**C. Evening Social** (optional; existing gazebo)
- Every hour at :45, for 3 minutes at the park gazebo.
- Two or three residents are borrowed from the pedestrians, the way the pacers are.
- Players gather, chat (Roblox chat) and use Roblox's emotes.
- Attending to the end counts toward a Community achievement. Recommended reward: **none**
  (achievement only).

**The schedule:** Running Club at :00, Clean-up at :30, Social at :45. There's always something
within 30 minutes, and never two at once.

## 6. Leaderboards and recognition

| Piece | How | Notes |
|---|---|---|
| **Here tab** (Roblox player list) | `leaderstats` with **Level** | Today the game has none. |
| **Friends and Global tabs** | Roblox's built-in leaderboard. The server writes one integer per player to one OrderedDataStore, key `User_<UserId>`. | **Professional XP** (grows with every job and never resets). You register the store in Creator Hub and turn on the active leaderboard; this needs the published game. |
| **Weekly Community Board** | A sign inside the Community Center (SurfaceGui on an existing wall): this week's top 10 for **jobs finished**, and this week's Running Club and Clean-up regulars. | Stored in an OrderedDataStore per week (`Week_2026_50`, key `User_<UserId>`), written when a job finishes (batched every 60 s). Read every 5 min and cached. Names are Roblox display names (no filtering needed). |
| **Recognition** | Community achievements (below). Last week's top 3 shown on the board as "Neighbors of the week". | Recognition only; no rewards, like every achievement today. |

**New achievements** (Community category, Bronze to Silver; the three home-visit achievements
moved to the property backlog):
- Running Mates: finished a run with others.
- Clean Park: 5 Park Clean-ups.
- Good Neighbor: 5 Evening Socials (only if the Social is built).
- Community Regular: took part in each of the community events at least once.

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
| `Server/Services/LeaderboardService` | leaderstats; OrderedDataStore writes (batched, pcall); the weekly board read and cache. |
| `Shared/Util/Invites` | Pure invitation rules (cooldowns, policies per kind, the block list, the three settings), for Lune tests. |
| `Shared/Util/PublicProfile` | Pure profile builder: the save in, the public card out. Tests prove that cash, the Bank and earnings stay private. |
| `Client/Controllers/SocialController` | Invitation cards, the block list hand-off, the arrow. |
| Event plug-ins `Collect` (Park Clean-up) and `Gathering` (Evening Social) | Inside EventService, the way `Route` is. |

**Changed**

| Script | Change |
|---|---|
| PhoneController (Contacts) | People tab, profile page, invitation card slot, the "Who can invite me" and "Show career earnings" settings. |
| CommunityApp | Runners list, the new events, the new achievements. |
| EventService and Config/Events | Two new events and their plug-ins; invitations to events. |
| Config/Achievements and AchievementLogic | The new achievements and their statistics. |
| PlayerDataService and Template | The settings below; new statistics. |
| Net | Remotes: `Invite`, `InviteAnswer`, `GetProfile`, `SocialUpdate`, `BlockList`. |
| A Community Center wall (Studio) | The board's SurfaceGui. |

**Not changed:** HomeService, HomeController, HomeApp and the apartment.

**Save data** (added through Reconcile, so old saves get defaults):
- `Settings.InviteFrom = "Everyone"`
- `Settings.ShowEarnings = false`
- `Stats.RunsTogether = 0`, `Stats.CleanUps = 0`, `Stats.Socials = 0`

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
- **Performance:**
  - The Clean-up's litter is server parts: 30 anchored parts at most, with no collision for
    players, removed at the end.
  - The board is one SurfaceGui.

## 10. Phases and effort

| Phase | Content | Effort |
|---|---|---|
| **8.1 Social foundation** | InviteService and Util/Invites; the settings; the block list; People tab; profiles and PublicProfile; Roblox's game invite; Lune tests | About 2 sessions |
| **8.2 Community activities** | Running Club together and invitations; Park Clean-up (`Collect`); Evening Social (`Gathering`, if approved); achievements | About 2 sessions |
| **8.3 Leaderboards and recognition** | leaderstats; Friends and Global OrderedDataStore; weekly board in the Community Center; Neighbors of the week | About 1 session, plus your Creator Hub steps |
| **8.4 Testing and closeout** | Multi-player Studio tests, phone layouts (7B), docs, the checklist's new Part L, the guide's session for two players | About 1 session |

**Total:** about 6 sessions, down from 8 with home visits deferred. Dropping the Evening Social
saves about half a session; dropping the weekly board saves about half a session.

**Decisions still needed:**
1. **Who can invite me, by default:** I recommend **Everyone in this server**, with "Friends only"
   and "No one" one tap away.
2. **Park Clean-up reward:** I recommend 30 XP and an achievement, with no pay.
3. **Evening Social:** build it (achievement only), or defer it.
4. **Leaderboard statistic:** Professional XP (recommended); weekly board: jobs finished this week.
5. **Profile earnings:** hidden unless the player opts in (recommended), or never shown.

## 11. Testing

| Kind | What |
|---|---|
| **Lune** | Invitation rules (setting, block, cooldowns, expiry, 3 declines, per-minute cap, event window, busy invitee); PublicProfile (cash, the Bank, earnings, inventory and home layout never present); weekly key from a date; Clean-up completion; new achievements |
| **Studio, one player** | Phone UI in all three 7B layouts; People and profile; the board; the events with NPCs |
| **Studio, Server & Clients (2–3 players)** | Invite, accept, decline, expire, cooldown, block. Clean-up with a shared pile. Runners list and finish card. Profiles of each other. You press Start (Test tab, 2–3 players) and I do the rest, as in Part B. |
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
- **Clean-up and jobs:** litter for the event is separate from job litter, and no job site is
  reserved by the event.
- **Studio can't test more than one player with my tools alone**, so multi-player tests need you to
  press Start.

## 13. Deferred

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
