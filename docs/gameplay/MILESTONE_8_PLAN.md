# Milestone 8: social and community (plan for review)

Written 2026-12-13, after Milestone 7B was approved as development complete. The baseline is
commits 1e45103, b5466eb and 6a081a2, place version 440 and 236 passing tests. **Nothing here is
built.** Implementation waits for your review.

**The aim:** meaningful time with other players, mostly by reusing what Maplewood already has. A
small, careful milestone, so that finishing Maplewood and starting Westbridge (the Level 30 launch
path) isn't delayed. Four of your five priorities are recommended in full; the fifth (gatherings)
is recommended in a small form.

## 1. Summary

| # | Feature | Recommended scope |
|---|---|---|
| 1 | **Home visits** | Invite a player in this server to your home; they see **your** furniture and decorations, can't change anything, and can leave at any time. |
| 2 | **Player profiles** | A profile card for anyone in the server: level and title, stars, career, skills, fitness, achievements and home. Cash and money stay private. |
| 3 | **Community activities** | The Running Club becomes a group activity (who's running, finishing together, inviting a friend). One new event, a **Park Clean-up**, reuses the litter pickup and the park. |
| 4 | **Leaderboards and recognition** | Level in Roblox's player list. A **weekly Community Board** in the Community Center. Roblox's built-in Friends and Global leaderboard tabs. Five Community achievements. |
| 5 | **Gatherings** | A small **Evening Social** at the park gazebo, run as a Community event, with neighbors (NPCs) joining. Optional: see the decisions in section 11. |

There is **no free text anywhere**: every invitation, card and notice is the game's own wording,
and conversation stays in Roblox's chat. That removes the biggest safety and moderation cost.

## 2. Existing systems we reuse

| System | What it gives Milestone 8 |
|---|---|
| **HomeService and HomeController** (7.2) | The server keeps each home's layout (spots and decor, item ids only). Each player's screen builds the furniture locally, with no collision. A visit is the guest's screen building the **host's** layout instead of their own, which needs no new parts, models or physics. |
| **Pieces / Props** | Furniture models already come to each screen on demand. A guest needs the host's pieces, served the same way. |
| **PlayerDataService** | Everything a profile shows is already saved: level, stars, Stats (jobs, perfect jobs, packages), SkillXP, Fitness XP, Achievements, Homes, Wardrobe, FirstJoinTime. Settings and attributes already flow back to the client (the 7B settings did). |
| **EventService** (5A) | Real-world schedule, gathering, sign-in, plug-in activities by `kind`, pausing calls, rewards once per run, NPC pacers borrowed from PedestrianService. A Park Clean-up and an Evening Social are two new plug-ins on the same rails. |
| **AchievementService and Config/Achievements** | A "Community" category already exists, rewards are recognition only, and the medal notice and the Community app's Achievements tab already exist. |
| **Contacts (phone)** | Customer rows, portraits and actions. A new **People** tab lists the players in this server, and opening one shows their profile. |
| **Phone notices** (calls, toasts, held notices from 7B) | An invitation arrives as a small card that never covers a ringing call. |
| **NavigationController** | The arrow to the host's home and to the event's meeting point. |
| **CallService.setPaused and isBusy** | A guest's job calls pause while visiting, as during events. |
| **RateLimiter** | Invitation cooldowns and spam limits. |
| **The Community Center, park, fountain and gazebo; the residents and pedestrians** | Every new location in this plan is an existing one. There are no new buildings. |

## 3. Home visits

### 3.1 How it works with the shared apartment

Today every player lives in the same physical studio (Studio1A). Each screen draws its own
player's furniture there, with no collision, so two players in the studio each see their own home.

**A visit:**
1. The host must be **inside their home** to invite. They open People in the phone, choose a
   player, and tap **Invite to my home**.
2. The guest gets a card: **"Alex invited you to their home"** with **Go** and **No thanks**. Answers
   left alone expire after 60 seconds.
3. On **Go**:
   - The server opens a visit session.
   - The guest's screen switches to the host's layout: it hides the guest's own furniture and
     builds the host's.
   - The arrow leads to the apartment. A **Take me there** button moves the guest to the hallway
     outside the door, but only when they aren't on a job.
4. While visiting:
   - The guest sees exactly what the host sees: the host's sofa, bed, decorations and the
     studio's own pieces that the host kept.
   - A banner reads "Visiting Alex's home · Leave".
   - The Home app is read-only ("You're visiting. Your own home is unchanged.").
   - Previews and Restore are hidden.
   - If the host changes a piece, the guest sees it change.
5. **A visit ends** when any of these happens; the guest's own home comes back on their screen at
   once:
   - the guest taps **Leave**;
   - the guest walks out of the home (a server check every 2 s, with 10 s of grace for the doorway);
   - the host taps **End visit** (for everyone) or **Ask to leave** (for one guest);
   - the host leaves the home or the server;
   - the guest accepts a job, or joins an event.

**A third player** who wasn't invited still sees their own furniture when they walk into the
studio, exactly as today. Nothing of the host's is shown to them. This is the shared-apartment
fiction we already accepted in 7.2. Because furniture has no collision, nobody bumps into anything
they can't see.

### 3.2 Privacy and protection

- **What the guest's screen gets:** a **public home view**: the home id, the item id in each spot
  and decoration place, and the host's display name. Nothing else: no cash, inventory list,
  storage, purchase history or prices.
- **Visitors can't change anything.**
  - Every home remote already acts only on the sender's own save, so a guest's changes can only
    ever touch the guest's own home.
  - Visit state lives on the server. The client can't claim to be a guest or a host.
- **Limits:**
  - up to 4 guests per host at once;
  - one visit at a time per guest;
  - no visits during the guest's active job.
- Visits are **never saved**. A rejoin always starts outside any visit.

### 3.3 Built for later homes

A home in Config/Lifestyle already has a model path and spots. The visit design keys everything by
**(host user id, home id)** and asks the home for an **access policy**:

| Home kind (later) | Physical model | Access policy |
|---|---|---|
| Shared apartment (today) | One shell for everyone; each screen draws a layout | Anyone walks in; a guest's screen draws the host's layout |
| Individually owned apartment unit or house (Westbridge, Brookhaven) | One lot per owner per server, assigned on join | The door opens for the owner and their current guests; the same layout drawing |
| Luxury estate, private party venue | A reserved server (TeleportService, ReservedServerId) holding one home | Entry only by invitation, the whole party teleported together (Party API) |
| Commercial property (a player's shop or office) | A lot like a house | Public opening hours; staff and partners by role |

Milestone 8 builds only the first row. The **VisitService** API (`invite`, `begin`, `end`,
`guestsOf`, `hostOf`) and the public home view stay the same for the other rows. Only the access
policy and the place a guest is taken to change.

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
| Lifestyle | Home name, number of furniture pieces, the vehicle they ride | Inventory list, prices |

**Actions on a profile:**
- **Invite to my home** (when you're home);
- **Invite to the Running Club** (during the 5 minutes before a run);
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
- **Invite to the run** sends a card that offers the arrow to the fountain.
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
| **Recognition** | Five Community achievements (below). Last week's top 3 shown on the board as "Neighbors of the week". | Recognition only; no rewards, like every achievement today. |

**New achievements** (Community category, Bronze to Silver):
- First Guest: hosted a visit.
- Good Host: 10 guests welcomed.
- Visitor: visited a home.
- Running Mates: finished a run with others.
- Clean Park: 5 Park Clean-ups.

## 7. Social safety

| Safeguard | How |
|---|---|
| **No player-written text** | Every card is fixed wording with display names, and chat stays in TextChatService. Nothing needs TextService filtering. |
| **Who can invite me** | A setting in the phone: **Everyone in this server**, **Friends only** or **No one**. The default needs your decision (section 11); I recommend **Everyone in this server**. |
| **Blocking** | The client reads Roblox's block list (`StarterGui:GetCore("GetBlockedUserIds")` and the blocked/unblocked events) and tells the server for this session. Blocked players can't invite you, don't see you in People, and are refused from your home. A client can only ever block for itself. |
| **Declining** | "No thanks" on every card. Declines are silent to the inviter: they see only "Not this time". |
| **Cooldowns** | One open invitation per pair. After a decline or an expiry, no new invitation to that player for 5 minutes. After 3 declines from the same player in one session, invitations from them are declined automatically for that session. At most 3 invitations sent per minute. All checked on the server (RateLimiter). |
| **Leaving** | A guest can always leave in one tap. A host can always ask one guest to leave, or end the visit for everyone. |
| **Never during work** | No visit invitations reach a player on a job or a call. A ringing call is never covered (7B). |
| **Nothing to trade** | No gifting, lending or money between players (deferred: exploit and scam risk). |

## 8. Scripts and data

**New**

| Script | Purpose |
|---|---|
| `Server/Services/InviteService` | One invitation system for every kind: `Visit` now; `Event`; later `Party`, `Partnership`, `Subcontract`, `JobOffer`. It holds pending invitations, expiry, policy per kind, cooldowns, the block list and "who can invite me". |
| `Server/Services/VisitService` | Visit sessions: the host, guests, home id, ending rules, the public home view, and updates to guests when the host changes a piece. |
| `Server/Services/PlayerCardService` | Builds and sends public profiles on request (rate-limited). Not named ProfileService, so it can't be confused with the save library. |
| `Server/Services/LeaderboardService` | leaderstats; OrderedDataStore writes (batched, pcall); the weekly board read and cache. |
| `Shared/Util/Invites` | Pure invitation rules (cooldowns, policies, the block list, the three settings), for Lune tests. |
| `Shared/Util/PublicProfile` | Pure profile builder: the save in, the public card out. Tests prove that cash, the Bank and earnings stay private. |
| `Shared/Util/Visits` | Pure visit state machine (begin, end reasons, limits). |
| `Client/Controllers/SocialController` | Invitation cards, the visit banner, the block list hand-off, the arrow. |
| Event plug-ins `Collect` (Park Clean-up) and `Gathering` (Evening Social) | Inside EventService, the way `Route` is. |

**Changed**

| Script | Change |
|---|---|
| HomeController | Draw a given layout: own or visited. Guest mode: banner, read-only. |
| HomeApp | Read-only while visiting. |
| PhoneController (Contacts) | People tab, profile page, invitation card slot. |
| CommunityApp | Runners list, the new events, the five achievements. |
| EventService and Config/Events | Two new events and their plug-ins; invite to the run. |
| Config/Achievements and AchievementLogic | Five achievements and their statistics. |
| PlayerDataService and Template | The settings below; new statistics. |
| Net | Remotes: `Invite`, `InviteAnswer`, `VisitAction`, `GetProfile`, `SocialUpdate`, `BlockList`. |
| A Community Center wall (Studio) | The board's SurfaceGui. |

**Save data** (added through Reconcile, so old saves get defaults):
- `Settings.InviteFrom = "Everyone"`
- `Settings.ShowEarnings = false`
- `Stats.GuestsHosted = 0`, `Stats.HomesVisited = 0`, `Stats.RunsTogether = 0`,
  `Stats.CleanUps = 0`, `Stats.Socials = 0`

Visits, invitations and the block list are session-only and never saved.

## 9. Multiplayer and persistence architecture

- **Server-authoritative throughout.** The client sends only intents: invite this user id, answer
  this invitation id, leave, end. The server checks everything: both players are in the server, the
  setting, the block list, cooldowns, host at home, guest not working.
- **One server, one community.** Invitations, visits and profiles work inside one server in
  Milestone 8. For friends elsewhere, **Invite friends to play** uses Roblox's own invite prompt
  (`SocialService:CanSendGameInviteAsync`, `PromptGameInvite`), and players in a Roblox Party
  arrive together (`Player.PartyId`). Cross-server invitations (MessagingService) are deferred.
- **Leaving cleans up.** PlayerRemoving ends that player's visits as host or guest and clears their
  invitations. Each guest's screen restores their own home.
- **DataStore budget.**
  - Leaderboard writes are batched, at most one per player every 60 s, on leave, and on shutdown
    (BindToClose).
  - Board reads happen every 5 minutes per server.
  - All are wrapped in pcall; on failure the board keeps its last copy and says "Updating…".
  - This is well within Roblox's limits for a server of this size.
- **RTBF:** leaderboard keys use the `User_<UserId>` pattern Roblox's automated
  right-to-be-forgotten needs. You'd register the template in Creator Hub.
- **Performance:**
  - A guest's screen builds at most the host's pieces (as for their own home).
  - The Clean-up's litter is server parts. 30 anchored parts at most, with no collision for
    players, removed at the end.
  - The board is one SurfaceGui.

## 10. Phases and effort

| Phase | Content | Effort |
|---|---|---|
| **8.1 Social foundation** | InviteService and Util/Invites; the settings; the block list; People tab; profiles and PublicProfile; Roblox's game invite; Lune tests | About 2 sessions |
| **8.2 Home visits** | VisitService and Util/Visits; the public home view; HomeController guest mode; banner, Leave, End visit, Ask to leave; Take me there; the arrow; live updates; achievements | About 2 sessions |
| **8.3 Community activities** | Running Club together and invites; Park Clean-up (`Collect`); Evening Social (`Gathering`, if approved); achievements | About 2 sessions |
| **8.4 Leaderboards and recognition** | leaderstats; Friends and Global OrderedDataStore; weekly board in the Community Center; Neighbors of the week | About 1 session, plus your Creator Hub steps |
| **8.5 Testing and closeout** | Multi-player Studio tests, phone layouts (7B), docs, the checklist's new Part L, the guide's session for two players | About 1 session |

**Total:** about 8 sessions, roughly the size of Milestone 7A. Dropping the Evening Social saves
about half a session; dropping the weekly board saves about half a session.

## 11. Decisions for you

1. **Who can invite me, by default:** I recommend **Everyone in this server**, with "Friends only"
   and "No one" one tap away. "Friends only" is safer but quieter in small servers.
2. **Park Clean-up reward:** I recommend 30 XP and an achievement, with no pay.
3. **Evening Social:** build it (achievement only), or defer it.
4. **Leaderboard statistic:** Professional XP (recommended), or Level, or lifetime jobs. Weekly
   board: jobs finished this week (recommended).
5. **Profile earnings:** hidden unless the player opts in (recommended), or never shown.

## 12. Testing

| Kind | What |
|---|---|
| **Lune** | Invitation rules (setting, block, cooldowns, expiry, 3 declines, per-minute cap); visit state machine (every end reason, 4-guest cap, job and event conflicts); PublicProfile (cash, the Bank, earnings and inventory never present); weekly key from a date; Clean-up completion; new achievements |
| **Studio, one player** | Phone UI in all three 7B layouts; People and profile; the board; the events with NPCs |
| **Studio, Server & Clients (2–3 players)** | Invite, accept, decline, expire, cooldown, block. The guest sees the host's furniture while the host sees the same, and a third player sees their own. Live update on a host change. Every way a visit ends. A guest's edits never touch the host. Clean-up with a shared pile. Runners list. You press Start (Test tab, 2–3 players) and I do the rest, as in Part B. |
| **Party Simulator** | Players in a party arrive and are listed together |
| **Published game (you)** | OrderedDataStore leaderboard tabs after registering in Creator Hub; settings and new statistics persist after a rejoin; Roblox's game invite |
| **Real phones (you)** | Invitation cards and People in portrait and landscape; tapping Go and Leave; the board readable |

## 13. Risks and limitations

- **The shared studio fiction.** Each player sees their own furniture unless visiting, so a host
  and an uninvited third player in the studio see different rooms. This is accepted today; visits
  don't make it worse. Owned homes in later districts remove it (section 3.3).
- **Small servers.** Social features need people. Roblox's invite prompt, parties, and the
  schedule (something every 30 minutes) help. Your server size setting is still to be confirmed
  (Milestone 6 note).
- **Block list on the client.** Roblox exposes the block list to the player's own client only. A
  modified client could hide its own blocks but can't affect anyone else, so the risk is nil.
- **Leaderboards need the published game** and a Creator Hub step. Studio can't show the Friends
  and Global tabs.
- **DataStore outages:** the board shows its last copy; gameplay never waits on it.
- **Clean-up and jobs:** litter for the event is separate from job litter, and the park's job sites
  are kept free during the 4 minutes, the way the Running Club reserves nothing.
- **Studio can't test more than one player with my tools alone**, so multi-player tests need you to
  press Start.

## 14. Recommended for deferral

- Cross-server invitations and profiles, and visiting when the host is offline (MessagingService
  and stored home views).
- Home ratings, house tours and "Home of the week".
- Co-op jobs (two players on one job): it changes pay and the job system. Better with businesses
  and subcontracting in Westbridge.
- Gifting, trading and lending money or items.
- Custom text: home names, signs, party invitations with messages.
- Private parties, catering, weddings and corporate events: reserved servers, venues and payments.
  Built on InviteService (kind `Party`) and the access policies in 3.3.
- Business partnerships, contract bidding, subcontracting, employees and management: InviteService
  kinds `Partnership`, `Subcontract` and `JobOffer`, and the profile's career section. They belong
  with business ownership.
- Weekly rewards for leaderboard places, crews and guilds, a photo mode, and custom emotes.

**Do not begin implementation until this plan is reviewed.**
